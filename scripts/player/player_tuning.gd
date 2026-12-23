class_name PlayerTuning
extends Resource
## How Mack feels to control. Tuned in movement_lab, used everywhere.

@export var climb_speed: float = 170.0
@export var sink_speed: float = 150.0
## How quickly Mack reaches his climb or sink speed. Higher is snappier.
@export var vertical_response: float = 700.0
@export var throttle_speed: float = 170.0
## Seconds of climbing available from a full tank.
@export var flight_seconds: float = 2.5
## Seconds of running needed to refill an empty tank.
@export var refill_seconds: float = 1.0
@export var unlimited_flight: bool = false
## Seconds between bolts. Kept above 1/3 so the muzzle flash stays under three per second.
@export var fire_interval: float = 0.36


func copy_from(other: PlayerTuning) -> void:
	climb_speed = other.climb_speed
	sink_speed = other.sink_speed
	vertical_response = other.vertical_response
	throttle_speed = other.throttle_speed
	flight_seconds = other.flight_seconds
	refill_seconds = other.refill_seconds
	unlimited_flight = other.unlimited_flight
	fire_interval = other.fire_interval
