@abstract
class_name Addition
extends Node
## Something that only some devices add to the game. The game runs without it and knows nothing of it.


## Called once, before it enters the tree.
@abstract func join(stage: Stage, battle: Battle) -> void
