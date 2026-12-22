export type TargetKind = 'letter' | 'vowel' | 'word';

export interface ValidatedPronunciationRequest {
  targetText: string;
  targetKind: TargetKind;
  audioBase64: string;
  mimeType: string;
  ageGroup: number;
}

export interface PronunciationAssessmentResult {
  score: number;
  stars: number;
  isMatch: boolean;
  feedbackAr: string;
  tipAr: string;
}

export const MIN_AUDIO_BYTES = 400;
export const MAX_AUDIO_BYTES = 262144; // 256 KiB cap (~5s AAC mono 32kbps is ~20 KiB)
export const MAX_TARGET_TEXT_LEN = 32;
// Restrict pronunciation targets strictly to Arabic letters, harakat, and spaces
// to prevent arbitrary prompt injection through the paid Gemini proxy.
const ALLOWED_ARABIC_TARGET_RE = /^[\u0600-\u06FF\s]{1,32}$/;

const ALLOWED_MIME_TYPES = new Set([
  'audio/mp4',
  'audio/m4a',
  'audio/aac',
  'audio/wav',
  'audio/webm',
  'audio/ogg',
]);

const ALLOWED_KINDS = new Set<TargetKind>(['letter', 'vowel', 'word']);

export function validatePronunciationInput(raw: unknown): ValidatedPronunciationRequest {
  if (!raw || typeof raw !== 'object') {
    throw new Error('invalid-argument:request-body');
  }
  const data = raw as Record<string, unknown>;

  const targetText = typeof data.targetText === 'string' ? data.targetText.trim() : '';
  if (
    targetText.length === 0 ||
    targetText.length > MAX_TARGET_TEXT_LEN ||
    !ALLOWED_ARABIC_TARGET_RE.test(targetText)
  ) {
    throw new Error('invalid-argument:target-text');
  }

  const rawKind = typeof data.targetKind === 'string' ? data.targetKind.trim() : 'letter';
  if (!ALLOWED_KINDS.has(rawKind as TargetKind)) {
    throw new Error('invalid-argument:target-kind');
  }
  const targetKind = rawKind as TargetKind;

  const mimeType = typeof data.mimeType === 'string' ? data.mimeType.trim().toLowerCase() : '';
  if (!ALLOWED_MIME_TYPES.has(mimeType)) {
    throw new Error('invalid-argument:mime-type');
  }

  const audioBase64 = typeof data.audioBase64 === 'string' ? data.audioBase64.trim() : '';
  if (audioBase64.length === 0 || !/^[A-Za-z0-9+/]+={0,2}$/.test(audioBase64)) {
    throw new Error('invalid-argument:audio-encoding');
  }

  const decodedBytes = Buffer.from(audioBase64, 'base64').byteLength;
  if (decodedBytes < MIN_AUDIO_BYTES) {
    throw new Error('invalid-argument:audio-too-short');
  }
  if (decodedBytes > MAX_AUDIO_BYTES) {
    throw new Error('invalid-argument:audio-too-large');
  }

  const rawAge = typeof data.ageGroup === 'number' && Number.isFinite(data.ageGroup)
    ? Math.round(data.ageGroup)
    : 6;
  const ageGroup = Math.min(10, Math.max(3, rawAge));

  return { targetText, targetKind, audioBase64, mimeType, ageGroup };
}

export function normalizeAssessmentJson(rawText: string): PronunciationAssessmentResult {
  const cleaned = rawText
    .replace(/^```(?:json)?\s*/i, '')
    .replace(/\s*```$/i, '')
    .trim();

  let parsed: Record<string, unknown>;
  try {
    const obj = JSON.parse(cleaned);
    if (!obj || typeof obj !== 'object') {
      throw new Error('not-object');
    }
    parsed = obj as Record<string, unknown>;
  } catch {
    throw new Error('internal:malformed-model-json');
  }

  const rawScore = typeof parsed.score === 'number' && Number.isFinite(parsed.score)
    ? parsed.score
    : 0;
  const score = Math.min(100, Math.max(0, Math.round(rawScore)));
  const stars = score >= 85 ? 3 : score >= 60 ? 2 : score >= 35 ? 1 : 0;
  const isMatch = typeof parsed.isMatch === 'boolean' ? parsed.isMatch : score >= 65;

  const feedbackAr = typeof parsed.feedbackAr === 'string' && parsed.feedbackAr.trim().length > 0
    ? parsed.feedbackAr.trim().slice(0, 140)
    : isMatch
      ? 'مُمْتَازٌ يَا بَطَلُ! نُطْقُكَ وَاضِحٌ وَجَمِيلٌ.'
      : 'مُحَاوَلَةٌ رَائِعَةٌ! اِسْتَمِعْ مَرَّةً أُخْرَى ثُمَّ حَاوِلْ بِهُدُوءٍ.';

  const tipAr = typeof parsed.tipAr === 'string'
    ? parsed.tipAr.trim().slice(0, 180)
    : '';

  return { score, stars, isMatch, feedbackAr, tipAr };
}

export interface FixedWindowState {
  windowStartMs: number;
  count: number;
}

/**
 * Pure fixed-window counter transition used by the Firestore-backed
 * distributed rate limiter so cold starts and multi-instance scaling cannot
 * reset caller quotas.
 */
export function evaluateFixedWindow(
  prev: FixedWindowState | null | undefined,
  nowMs: number,
  maxRequests: number,
  windowMs: number,
): { allowed: boolean; next: FixedWindowState } {
  if (!prev || !Number.isFinite(prev.windowStartMs) || nowMs - prev.windowStartMs >= windowMs) {
    return {
      allowed: true,
      next: { windowStartMs: nowMs, count: 1 },
    };
  }
  if (prev.count >= maxRequests) {
    return {
      allowed: false,
      next: prev,
    };
  }
  return {
    allowed: true,
    next: { windowStartMs: prev.windowStartMs, count: prev.count + 1 },
  };
}

export class SlidingWindowLimiter {
  private readonly hits = new Map<string, number[]>();

  constructor(
    private readonly maxRequests: number,
    private readonly windowMs: number,
  ) {}

  allow(key: string, nowMs: number): boolean {
    const cutoff = nowMs - this.windowMs;
    const list = (this.hits.get(key) ?? []).filter((t) => t > cutoff);
    if (list.length >= this.maxRequests) {
      this.hits.set(key, list);
      return false;
    }
    list.push(nowMs);
    this.hits.set(key, list);
    return true;
  }
}
