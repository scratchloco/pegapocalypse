class_name Player
extends CharacterBody2D
## Mack, the Pegacorn.

enum MovementState {
	GROUND_RUN, ## Running along the floor.
	CEILING_RUN, ## Inverted (flip_v = true), running along the ceiling.
	FLYING, ## Mid-air between the two, with brief flap/hover control.
}

var state: MovementState = MovementState.GROUND_RUN

# TODO: state transitions, horizontal throttle, firing from HornMuzzle.
