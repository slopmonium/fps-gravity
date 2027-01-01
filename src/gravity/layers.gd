class_name Layers
## The physics layers, by what they are for. The names match Project Settings > Layer Names.

const STRUCTURE := 1 << 0 ## Walls, floors and ceilings. Gravity can point at these.
const CYLINDERS := 1 << 1 ## Columns and tubes that gravity can wrap around.
const PROPS := 1 << 2 ## Solid, but the gravity ray passes through.
const PLAYER := 1 << 3
const ENEMIES := 1 << 4
const PICKUPS := 1 << 5

const GRAVITY := STRUCTURE | CYLINDERS ## All that the gravity ray can hit.
const SOLID := STRUCTURE | CYLINDERS | PROPS ## All that stops a body or a bullet.
