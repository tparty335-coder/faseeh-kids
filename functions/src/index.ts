import { createHash } from 'node:crypto';
import { getApps, initializeApp } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { defineSecret } from 'firebase-functions/params';
import {
  evaluateFixedWindow,
  FixedWindowState,
  normalizeAssessmentJson,
  validatePronunciationInput,
} from './validation';

if (getApps().length === 0) {
  initializeApp();
}

const GEMINI_API_KEY = defineSecret('GEMINI_API_KEY');
const GEMINI_MODEL = 'gemini-2.5-flash';
const RATE_LIMIT_MAX_REQUESTS = 20;
const RATE_LIMIT_WINDOW_MS = 10 * 60 * 1000;
const RATE_LIMIT_COLLECTION = '_rate_limits';

/**
 * Transaction-atomic distributed rate limiter backed by Cloud Firestore.
 * Collection `_rate_limits` is denied to all clients via `firestore.rules` default deny.
 * Zero audio, text, or PII is ever stored — only a SHA-256 hash of callerKey + window counter.
 */
async function checkDistributedRateLimit(callerKey: string): Promise<boolean> {
  const docId = createHash('sha256').update(callerKey).digest('hex');
  const db = getFirestore();
  const ref = db.collection(RATE_LIMIT_COLLECTION).doc(docId);
  const nowMs = Date.now();

  return db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const prev = snap.exists ? (snap.data() as FixedWindowState) : null;
    const { allowed, next } = evaluateFixedWindow(
      prev,
      nowMs,
      RATE_LIMIT_MAX_REQUESTS,
      RATE_LIMIT_WINDOW_MS,
    );
    if (allowed) {
      tx.set(ref, {
        windowStartMs: next.windowStartMs,
        count: next.count,
        expiresAtMs: next.windowStartMs + RATE_LIMIT_WINDOW_MS * 2,
      });
    }
    return allowed;
  });
}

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

    const allowed = await checkDistributedRateLimit(callerKey);
    if (!allowed) {
      throw new HttpsError('resource-exhausted', 'rate-limited');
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
