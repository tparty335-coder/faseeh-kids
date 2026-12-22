import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { defineSecret } from 'firebase-functions/params';
import {
  normalizeAssessmentJson,
  SlidingWindowLimiter,
  validatePronunciationInput,
} from './validation';

const GEMINI_API_KEY = defineSecret('GEMINI_API_KEY');
const GEMINI_MODEL = 'gemini-2.5-flash';

// Volatile in-memory rate limit (20 clips / 10 minutes per caller key).
// Zero audio or PII is ever logged or written to Storage/Firestore.
const rateLimiter = new SlidingWindowLimiter(20, 10 * 60 * 1000);

export const assessArabicPronunciation = onCall(
  {
    region: 'europe-west1',
    enforceAppCheck: true,
    cors: false,
    maxInstances: 5,
    memory: '256MiB',
    timeoutSeconds: 20,
    secrets: [GEMINI_API_KEY],
  },
  async (request) => {
    const callerKey =
      request.auth?.uid ??
      request.app?.appId ??
      request.rawRequest.ip ??
      'unknown';

    if (!rateLimiter.allow(callerKey, Date.now())) {
      throw new HttpsError(
        'resource-exhausted',
        'rate-limited',
      );
    }

    let validated;
    try {
      validated = validatePronunciationInput(request.data);
    } catch (err) {
      const msg = err instanceof Error ? err.message : 'invalid-argument';
      throw new HttpsError('invalid-argument', msg);
    }

    const apiKey = GEMINI_API_KEY.value();
    if (!apiKey) {
      throw new HttpsError('failed-precondition', 'missing-gemini-secret');
    }

    const prompt = [
      'أنت مدرّب مخارج حروف عربية لطيف ومشجّع للأطفال من عمر 3 إلى 10 سنوات.',
      `المطلوب نطقه (${validated.targetKind}): «${validated.targetText}». عمر الطفل: ${validated.ageGroup} سنوات.`,
      'قيّم نطق الطفل المسموع في التسجيل القصير بدقة ولطف. انتبه للفروق العربية الدقيقة مثل (ض/د، ص/س، ح/هـ، ط/ت، ق/ك، ع/أ) والحركات.',
      'إذا كان التسجيل صمتاً أو ضوضاء فقط بلا صوت طفل واضح، أعد score=0 وisMatch=false ونصيحة لطيفة للتحدث قرب الميكروفون.',
      'أعد JSON فقط دون أي نص إضافي بالبنية التالية:',
      '{"score": 0-100, "isMatch": true|false, "feedbackAr": "جملة تشجيع قصيرة مشكّلة", "tipAr": "نصيحة نطق عملية واحدة قصيرة إن لزم أو فراغ"}',
    ].join('\n');

    const url = `https://generativelanguage.googleapis.com/v1beta/models/${GEMINI_MODEL}:generateContent?key=${encodeURIComponent(apiKey)}`;
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 15000);

    let response: Response;
    try {
      response = await fetch(url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        signal: controller.signal,
        body: JSON.stringify({
          contents: [
            {
              role: 'user',
              parts: [
                { text: prompt },
                {
                  inline_data: {
                    mime_type: validated.mimeType,
                    data: validated.audioBase64,
                  },
                },
              ],
            },
          ],
          generationConfig: {
            temperature: 0.1,
            maxOutputTokens: 512,
            responseMimeType: 'application/json',
            // Disable hidden reasoning tokens so output budget is never consumed before JSON completes.
            thinkingConfig: { thinkingBudget: 0 },
          },
        }),
      });
    } catch (err) {
      if (err instanceof Error && err.name === 'AbortError') {
        throw new HttpsError('deadline-exceeded', 'upstream-timeout');
      }
      throw new HttpsError('unavailable', 'upstream-network-error');
    } finally {
      clearTimeout(timeoutId);
    }

    if (!response.ok) {
      if (response.status === 429) {
        throw new HttpsError('resource-exhausted', 'upstream-rate-limited');
      }
      throw new HttpsError('unavailable', `upstream-status-${response.status}`);
    }

    const body = (await response.json()) as {
      candidates?: Array<{
        content?: { parts?: Array<{ text?: string }> };
      }>;
    };
    const modelText = body.candidates?.[0]?.content?.parts?.[0]?.text ?? '';

    try {
      return normalizeAssessmentJson(modelText);
    } catch {
      throw new HttpsError('internal', 'malformed-assessment');
    }
  },
);
