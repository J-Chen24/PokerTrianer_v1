export const BUILT_IN_STRATEGY_PROFILES = [
  'tightPassive',
  'tightAggressive',
  'loosePassive',
  'looseAggressive',
  'baselineHeuristic',
] as const;
export type BuiltInStrategyProfile = (typeof BUILT_IN_STRATEGY_PROFILES)[number];

export function builtInProfileTitle(p: BuiltInStrategyProfile): string {
  switch (p) {
    case 'tightPassive':
      return 'Tight-Passive';
    case 'tightAggressive':
      return 'Tight-Aggressive';
    case 'loosePassive':
      return 'Loose-Passive';
    case 'looseAggressive':
      return 'Loose-Aggressive';
    case 'baselineHeuristic':
      return 'Baseline Heuristic';
  }
}

export function builtInProfileDescription(p: BuiltInStrategyProfile): string {
  switch (p) {
    case 'tightPassive':
      return 'Only continues with strong hands; almost never raises.';
    case 'tightAggressive':
      return 'Selective on continues but takes the betting lead with value.';
    case 'loosePassive':
      return 'Continues widely but rarely raises; leaks chips passively.';
    case 'looseAggressive':
      return 'Continues wide and applies pressure often.';
    case 'baselineHeuristic':
      return 'Uses the built-in advice engine recommendation directly.';
  }
}

export type StrategyProfileReference =
  | { kind: 'builtIn'; profile: BuiltInStrategyProfile }
  | { kind: 'custom'; profileId: string };

export const RAISE_SIZING_STYLES = ['smaller', 'balanced', 'larger'] as const;
export type RaiseSizingStyle = (typeof RAISE_SIZING_STYLES)[number];
