import type { Exercise } from '../types/models';

const TOKEN_SYNONYMS: Record<string, string[]> = {
  db: ['dumbbell'],
  dumbbell: ['db'],
  bb: ['barbell'],
  barbell: ['bb'],
  kb: ['kettlebell'],
  kettlebell: ['kb'],
  bw: ['bodyweight'],
  bodyweight: ['bw'],
  ohp: ['overhead press'],
  rdl: ['romanian deadlift'],
  sldl: ['stiff leg deadlift'],
  ez: ['ez bar'],
  flye: ['fly'],
  flyes: ['fly'],
  flys: ['fly'],
  calves: ['calf'],
  calf: ['calves'],
  abs: ['ab', 'abdominal'],
  ab: ['abs', 'abdominal'],
  pec: ['chest', 'pec'],
  pecs: ['chest', 'pec'],
  delts: ['shoulder', 'shoulders', 'delt'],
  delt: ['shoulder', 'shoulders', 'delt'],
  bi: ['bicep', 'biceps'],
  bicep: ['biceps'],
  tri: ['tricep', 'triceps'],
  tricep: ['triceps'],
  quad: ['quads'],
  ham: ['hamstring', 'hamstrings'],
  glute: ['glutes'],
};

/** Normalize text by lowercasing, replacing punctuation with spaces, and collapsing whitespace. */
function normalizeText(text: string): string {
  return text
    .toLowerCase()
    .replace(/[()\-/_,.']/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

/** Remove all non-alphanumeric characters for compound-word matching (e.g. "pullup" <-> "Pull-Up"). */
function compactText(text: string): string {
  return text.toLowerCase().replace(/[^a-z0-9]/g, '');
}

/** Simple Levenshtein edit distance for single-typo tolerance. */
function editDistance(a: string, b: string): number {
  if (a === b) return 0;
  if (Math.abs(a.length - b.length) > 1) return 2;

  const dp = Array.from({ length: b.length + 1 }, (_, i) => i);
  for (let i = 1; i <= a.length; i++) {
    let prev = i - 1;
    dp[0] = i;
    for (let j = 1; j <= b.length; j++) {
      const temp = dp[j];
      if (a[i - 1] === b[j - 1]) {
        dp[j] = prev;
      } else {
        dp[j] = 1 + Math.min(prev, dp[j], dp[j - 1]);
      }
      prev = temp;
    }
  }
  return dp[b.length];
}

function expandTokenVariants(token: string): string[] {
  const variants = new Set<string>([token]);

  // Basic plural stripping (e.g. "pushups" -> "pushup", "curls" -> "curl")
  if (token.length > 3 && token.endsWith('es')) {
    variants.add(token.slice(0, -2));
  }
  if (token.length > 2 && token.endsWith('s')) {
    variants.add(token.slice(0, -1));
  }

  const syns = TOKEN_SYNONYMS[token];
  if (syns) {
    for (const s of syns) variants.add(s);
  }

  return Array.from(variants);
}

/**
 * Matches an exercise against a user search query regardless of word order,
 * parentheses, hyphens, common gym abbreviations (db, bb, kb, ohp, rdl),
 * compound spacing (pullup vs pull-up), or minor typos.
 */
export function matchesExerciseQuery(exercise: Exercise, rawQuery: string): boolean {
  const normalizedQuery = normalizeText(rawQuery);
  if (!normalizedQuery) return true;

  const queryTokens = normalizedQuery.split(' ').filter(Boolean);
  if (queryTokens.length === 0) return true;

  const fields = [
    exercise.name,
    exercise.muscleGroup,
    exercise.equipment,
    ...(exercise.aliases ?? []),
  ];

  const normalizedFields = fields.map(normalizeText).filter(Boolean);
  const compactFields = fields.map(compactText).filter(Boolean);

  // Fast path: compact full-query match (e.g. "t bar" -> "tbar" matches "T-Bar Row")
  const compactFullQuery = compactText(normalizedQuery);
  if (compactFullQuery.length >= 4 && compactFields.some((cf) => cf.includes(compactFullQuery))) {
    return true;
  }

  const fieldWords = normalizedFields.flatMap((f) => f.split(' ')).filter(Boolean);
  const nameAndAliasWords = [exercise.name, ...(exercise.aliases ?? [])]
    .flatMap((f) => normalizeText(f).split(' '))
    .filter(Boolean);

  return queryTokens.every((token) => {
    const variants = expandTokenVariants(token);

    for (const variant of variants) {
      // Short tokens (1-2 chars) must match word prefixes to avoid noisy mid-word hits
      if (variant.length <= 2) {
        if (fieldWords.some((w) => w.startsWith(variant))) {
          return true;
        }
        continue;
      }

      // 1. Substring match on normalized fields (handles word-order & punctuation)
      if (normalizedFields.some((f) => f.includes(variant))) {
        return true;
      }

      // 2. Compound-word match (4+ chars) for "pullup" <-> "Pull-Up", "pushup" <-> "Push Up"
      const compactVariant = compactText(variant);
      if (compactVariant.length >= 4 && compactFields.some((cf) => cf.includes(compactVariant))) {
        return true;
      }
    }

    // 3. Single-typo tolerance on name/alias words (5+ chars, same starting letter)
    if (token.length >= 5) {
      if (
        nameAndAliasWords.some(
          (word) => word[0] === token[0] && editDistance(token, word) <= 1
        )
      ) {
        return true;
      }
    }

    return false;
  });
}
