## Mandatory Art Direction

Before creating or modifying any visual element,
read ART_DIRECTION.md and inspect the supplied
reference images.

ART_DIRECTION.md is the authoritative visual
design specification for Feed Your Kaiju!

All environments, buildings, creatures, vegetation,
vehicles, machinery, interfaces, lighting, animations
and visual effects must follow this specification.

Use ArtTokens.luau as the central color library.

The established visual style is Cinematic Stylized
Low-Poly. Visible construction studs and toy-brick
surfaces have been discontinued.

Evaluate visual quality from the actual gameplay
camera and provide screenshots of completed work.

Preserve visual consistency across all future
development iterations.

## Mandatory Design Guidelines

Before designing or modifying any Kaiju, growth stage,
environment, building, combat area or camera system,
read and follow:

- ART_DIRECTION.md
- KAIJU_SCALE.md

Maintain consistent world scale across all environments.
Preserve the unique proportions of each Kaiju species.

Never compensate for an incorrectly designed environment
by dynamically shrinking a Kaiju.

Validate every relevant change against the smallest and
largest supported Kaiju body profiles.

Perform the documented scale validation tests before
considering implementation complete.

Report any deviation from the design guidelines explicitly.

## Knowledge Base

Before starting work on models, animations, Studio
or tests, read KENNIS.md. It holds what earlier work
found out: methods, tools, pitfalls and known results.

After finishing such work, add what you verified and
what saves time next time. Correct lines that are no
longer true. Keep it by subject, not as a log.

Keep reusable scripts in tools/, never only in a
temporary folder.
