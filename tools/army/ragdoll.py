# How a soldier may fold when the game lets go of him. export.py turns this into axes and angles per joint.
# joint -> kind, kilo-like weight, then degrees. Ball: how far it swings and twists. Hinge: from, to (the way the limb folds).
RAGDOLL = {"Chest": ("Ball", 4, 25, 20), "Head": ("Ball", 1.5, 35, 40), "Arm": ("Ball", 1, 95, 60), "Fore": ("Hinge", .8, 0, 135), "Leg": ("Ball", 2, 60, 20), "Shin": ("Hinge", 1.6, 0, 130), "Hips": ("Root", 3)}
