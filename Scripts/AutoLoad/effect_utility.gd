#AutoLoad
#EffectUtility
extends Node

enum EffectType
{
	Burning,
	Poisoned,
	Drenched,
	Chilled,
	Frozen,
	Stunned,
}

const BURNING_DURATION: float = 16
const BURNING_INTERVAL: float = 2
const BURNING_DAMAGE: float = 3

const POISON_DURATION: float = 60
const POISON_INTERVAL: float = 5
const POISON_DAMAGE: float = 1

const DRENCHED_DURATION: float = 30

const CHILL_SLOW_PERCENT: float = 35
const CHILL_DURATION: float = 30

const FROZEN_DURATION: float = 10

const STUN_DURATION: float = 3
