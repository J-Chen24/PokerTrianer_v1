import type { BuiltInStrategyProfile } from '@pokertrainer/poker-engine';
import {
  BUILT_IN_STRATEGY_PROFILES,
  builtInProfileDescription,
  builtInProfileTitle,
} from '@pokertrainer/poker-engine';

export interface StrategyProfileOption {
  value: BuiltInStrategyProfile;
  title: string;
  description: string;
}

export function strategyProfileOptions(): StrategyProfileOption[] {
  return BUILT_IN_STRATEGY_PROFILES.map((value) => ({
    value,
    title: builtInProfileTitle(value),
    description: builtInProfileDescription(value),
  }));
}
