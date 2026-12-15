// Reach weapons stay unwieldy up close: their 2-tile attacks have -15% chance to hit an adjacent target for everyone.
// In vanilla and Reforged each weapon mastery removes this penalty for its own weapons (checked inside every skill with
// the mastery's IsSpecializedIn... property). Here it is put back for exactly those characters; everyone else already
// gets it from the skill itself, so it never applies twice. Applies to enemies with a mastery too.
// Exception: Spearwall's attacks never get it with Spear Mastery.
// Reforged's separate "Crowded" penalty (per adjacent enemy) is not touched.
local Penalty = -15;	// same as the skills' own

// Free attacks while Spearwall is up, i.e. outside the character's own turn (Spearwall ends when it starts). Reforged
// waives "Crowded" under the same condition.
local isSpearwallAttack = function( _actor )
{
	return _actor.getCurrentProperties().IsSpecializedInSpears && _actor.getSkills().hasSkill("effects.spearwall") && !::Tactical.TurnSequenceBar.isActiveEntity(_actor);
}

// _ignoresPenalty: whether the skill's own code skips the penalty for a character with these properties
local hookReachSkill = function( _script, _ignoresPenalty )
{
	::NWM.HooksMod.hook("scripts/skills/actives/" + _script, function(q) {
		q.onAnySkillUsed = @(__original) { function onAnySkillUsed( _skill, _targetEntity, _properties )
		{
			__original(_skill, _targetEntity, _properties);

			if (_skill != this || _targetEntity == null || this.getMaxRange() < 2)
				return;

			local actor = this.getContainer().getActor();
			if (!_ignoresPenalty(this, actor.getCurrentProperties()) || actor.getTile().getDistanceTo(_targetEntity.getTile()) != 1 || isSpearwallAttack(actor))
				return;

			_properties.MeleeSkill += Penalty;
			this.m.HitChanceBonus += Penalty;
		}}.onAnySkillUsed;

		// The skills hide their penalty line from characters with the mastery (and some never had one)
		q.getTooltip = @(__original) { function getTooltip()
		{
			local ret = __original();
			if (this.getMaxRange() < 2)
				return ret;

			foreach (entry in ret)
			{
				if ("text" in entry && typeof entry.text == "string" && entry.text.find("directly adjacent") != null)
					return ret;
			}

			ret.push({
				id = 6,
				type = "text",
				icon = "ui/icons/hitchance.png",
				text = "Has " + ::MSU.Text.colorNegative(Penalty + "%") + " chance to hit targets directly adjacent because the weapon is too unwieldy"
			});
			return ret;
		}}.getTooltip;
	});
}

local polearms = @(_skill, _p) _p.IsSpecializedInPolearms;
local axes = @(_skill, _p) _p.IsSpecializedInAxes;
local cleavers = @(_skill, _p) _p.IsSpecializedInCleavers;
local flails = @(_skill, _p) _p.IsSpecializedInFlails;
local hammers = @(_skill, _p) _p.IsSpecializedInHammers;
local maces = @(_skill, _p) _p.IsSpecializedInMaces;
local spears = @(_skill, _p) _p.IsSpecializedInSpears;

hookReachSkill("impale", polearms);		// also Reforged's Halberd version, which extends it
hookReachSkill("reap_skill", polearms);
hookReachSkill("repel", polearms);
hookReachSkill("rupture", polearms);
hookReachSkill("strike_skill", @(_skill, _p) _skill.m.ApplyAxeMastery ? _p.IsSpecializedInAxes : _p.IsSpecializedInPolearms);	// also the Halberd's Sunder
hookReachSkill("split_shield", axes);
hookReachSkill("rf_hook_shield_skill", axes);
hookReachSkill("rf_voulge_cleave_skill", cleavers);
hookReachSkill("rf_gouge_skill", cleavers);
hookReachSkill("rf_flail_pole_skill", flails);
hookReachSkill("rf_lash_pole_skill", flails);
hookReachSkill("censer_strike", flails);
hookReachSkill("censer_castigate_skill", flails);
hookReachSkill("batter_skill", hammers);
hookReachSkill("demolish_armor_skill", hammers);
hookReachSkill("knock_over_skill", maces);
hookReachSkill("crumble_skill", maces);
hookReachSkill("prong_skill", spears);
