import { std } from "wow/wotlk";

/**
 * Minimal smoke-test spell. Clones Shadow Bolt (686).
 * Copy this folder to forge/tswow-install/modules/acforge/datascripts/
 */
export const SMOKE_BOLT = std.Spells.create("acforge", "smoke-bolt", 686);

SMOKE_BOLT.Name.enGB.set("Forge Smoke Bolt");
SMOKE_BOLT.Description.enGB.set("Smoke test for the AC spell forge pipeline.");
