#AutoLoad
#EffectUtility
extends Node

enum EffectType
{
	NONE,
	BURNING,
	POISONED,
	DRENCHED,
	CHILLED,
	FROZEN,
	STUNNED,
	HASTED,
	CLOAKED,
	REJUVENATING,
	INTANGIBLE,
}

const BURNING_DURATION: float = 16
const BURNING_INTERVAL: float = 2
const BURNING_DAMAGE: float = 3

const POISON_DURATION: float = 60
const POISON_INTERVAL: float = 5
const POISON_DAMAGE: float = 1

const DRENCHED_DURATION: float = 30

const CHILL_DURATION: float = 30
const CHILL_SLOW_PERCENT: float = 35

const FROZEN_DURATION: float = 10

const STUN_DURATION: float = 3

const HASTED_DURATION: float = 45
const HASTED_INCREASE_PERCENT: float = 40

const CLOAKED_DURATION: float = 10

const REJUVENATING_DURATION: float = 30
const REJUVENATING_INTERVAL: float = 1
const REJUVENATING_AMOUNT: float = 5

const INTANGIBLE_DURATION: float = 10
