class_name FlyingMonkey
extends ObstacleBase
## Flying Monkey: one scene, three variants.

enum MonkeyType {
	DYNAMITE_BOMBER,
	CYBORG_GUNNER,
	CYMBAL_PUNK,
}

@export var monkey_type: MonkeyType = MonkeyType.DYNAMITE_BOMBER

# TODO: one attack pattern per variant.
