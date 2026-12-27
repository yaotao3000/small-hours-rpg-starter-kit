extends Node2D
## Draw a deterministic six-second cycle of sparks over the fireplace.

# A short cycle of cinders over the hearth. No particle resources required.
var clock := 0.0

## Advance by delta seconds and bound the clock to avoid floating-point drift.
func _process(delta: float) -> void:
	clock = fmod(clock+delta,6.0)
	queue_redraw()

## Stagger lifetimes with a golden-angle offset. A sine envelope fades both ends.
func _draw() -> void:
	for i in 32:
		var seed_angle := i*2.397
		var phase := fmod(clock/(3.0 if i%2 else 2.0) + i*0.618,1.0)
		var x := 1100 + 117*cos(seed_angle) + 18*sin(phase*9+seed_angle)
		var y := 633 - phase * (185 + 83*sin(seed_angle))
		var intensity := sin(phase*PI)
		var r := (1.8+cos(seed_angle))*intensity
		draw_circle(Vector2(x,y),r*2.6,Color(1.0,0.46,0.05,intensity*0.17),true,-1,true)
		draw_circle(Vector2(x,y),r,Color(1.0,0.85,0.34,intensity),true,-1,true)
