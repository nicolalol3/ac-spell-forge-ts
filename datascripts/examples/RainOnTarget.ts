import { std } from "wow/wotlk";
import { SpellImplicitTarget } from "wow/wotlk/std/Spell/SpellImplicitTarget";

/** Rain of Fire rank 1 — same damage/channel/trigger chain as 5740. */
const RAIN_OF_FIRE = 5740;

export const RAIN_ON_TARGET = std.Spells.create(
    "acforge",
    "rain-on-target",
    RAIN_OF_FIRE
);

RAIN_ON_TARGET.Name.enGB.set("Rain on Target");
RAIN_ON_TARGET.Subtext.enGB.set("ACForge Example");
RAIN_ON_TARGET.Description.enGB.set(
    "Calls down fire on an enemy target, dealing the same damage "
    + "as Rain of Fire but cast directly on the foe."
);

RAIN_ON_TARGET.TargetType.DEST_LOCATION.set(false);
RAIN_ON_TARGET.TargetType.UNIT_ENEMY.set(true);

const area = RAIN_ON_TARGET.Effects.get(0);
area.ImplicitTargetA.set(SpellImplicitTarget.DEST_TARGET_ENEMY);
