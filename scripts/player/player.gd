class_name Player
extends CharacterBody2D
## Mack, the Pegacorn.

enum MovementState {
	GROUND_RUN, ## Running along the ground.
	FLYING, ## In the air.
}

var state: MovementState = MovementState.GROUND_RUN

# TODO: state transitions, horizontal throttle, firing from HornMuzzle.
