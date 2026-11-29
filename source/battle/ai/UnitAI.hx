package battle.ai;

class UnitAi
{
    var unit:Unit;
    var allyGrid:Grid;
    var enemyGrid:Grid;

    var pointsPerSkill:Map<SkillData, Int> = [];

    public function new(unit:Unit, allyGrid:Grid, enemyGrid:Grid):Void{
        this.unit = unit;
        this.allyGrid = allyGrid;
        this.enemyGrid = enemyGrid;
    }

    public function getSkill():UnitAIDecision{        
        var mpAllowedSkills:Array<SkillData> = getMpAllowedSkills(unit.skills);

        var availableSkills:Array<SkillData> = getAvailableSkills(mpAllowedSkills);

        if(availableSkills.length <= 0){
            return{skillData: null, unit: unit, grid: enemyGrid, position: FlxPoint.get(1,1)};
        }

        var advantages = setAdvantageSpots(availableSkills);

        return(getFinalDecision(availableSkills, advantages));
    }

    function getMpAllowedSkills(startingSkills:Array<SkillData>):Array<SkillData>
    {
        var skills:Array<SkillData> = [];

        for(skill in startingSkills){
            if(skill.mpCost <= unit.mp.value){
                skills.push(skill);
            }    
        }

        return skills;
    }

    /**
     * check all skills and see which ones are able to affect units
     * @param startingSkills the full list of skills
     * @return Array<SkillData> the skills which will have an effect
     */
    function getAvailableSkills(startingSkills:Array<SkillData>):Array<SkillData>{
        var skills:Array<SkillData> = [];

        for(skill in startingSkills){
            var availableSpaces = PlayState.getAvailableSpacesForSkillType(skill.selectType, unit, [allyGrid, enemyGrid]);

            var spacesWithUnits:Array<GridSpace> = [];

            for(space in availableSpaces){
                var affectedSpacesWithUnits:Int = 0;

                for(affectedSpace in PlayState.getAffectedSpacesForSkill(skill.range, unit, space.grid, space.position)){
                    if(affectedSpace.unit != null) affectedSpacesWithUnits += 1;
                }

                if(affectedSpacesWithUnits > 0){
                    spacesWithUnits.push(space);
                }
            } 

            if(spacesWithUnits.length > 0){
                skills.push(skill);
            }
        }

        return skills;
    }

    /**
     * Find out the most advantageous spots to use each skill
     * @param skills 
     * @return Map<SkillData, GridSpace>
     */
    function setAdvantageSpots(skills:Array<SkillData>):Map<SkillData, GridSpace>{
        var advantages:Map<SkillData, GridSpace> = [];

        for(skill in skills){
            var highestPoints:Int = -1;

            // randomize so it doesnt only target the first guy
            var spaces = PlayState.getAvailableSpacesForSkillType(skill.selectType, unit, [allyGrid, enemyGrid]);
            FlxG.random.shuffle(spaces);
            
            for(space in spaces){
                var points:Int = 0;

                for(affectedSpace in PlayState.getAffectedSpacesForSkill(skill.range, unit, space.grid, space.position)){
                    if(affectedSpace.unit != null){
                        var affectedUnit = affectedSpace.unit;

                        switch(skill.type){
                            case "damage":                            
                                var dmg = PlayState.calculateSkillDamage(skill, affectedUnit, unit);

                                dmg += skill.effects.eff_exactdamage;

                                if(affectedUnit.hp.value - dmg <= 0){
                                    points += 9999; // get the kill
                                } else {
                                    points += Std.int(dmg * (1 + (skill.effects.eff_hpleech)));
                                }
                            case "healing":
                                var plac_hp:Int = affectedUnit.hp.value;

                                for(i in 0...skill.effects.eff_heal){
                                    plac_hp += 1;
                                    points += 1;

                                    if(plac_hp >= affectedUnit.maxHp.value){
                                        break;
                                    }
                                }
                            case "debuff" | "buff":
                                for(effect in skill.effects.eff_statuses){
                                    var hasThisEffect:Bool = false;
                                    for(containedeffect in affectedUnit.statuses){
                                        if(containedeffect.id == effect.id){
                                            hasThisEffect = true;
                                            break;
                                        }
                                    }
                                    if(hasThisEffect){
                                        points += 3;
                                    } else {
                                        points += 10;

                                        var statusData = Registry.get(StatusEffectData, effect.id);

                                        points += statusData.effects.eff_damage;
                                        points += statusData.effects.eff_heal;

                                        points += Std.int(CtUtil.getFullValue(statusData.passiveEffects.eff_damageTaken) * 75);
                                        points += Std.int(CtUtil.getFullValue(statusData.passiveEffects.eff_damageDealt) * 75);
                                    }
                                }
                            default: 
                                //
                        }
                    }
                }

                if(points > highestPoints){
                    advantages.set(skill, space);
                    pointsPerSkill.set(skill, points);
                    highestPoints = points;
                }
            }
        }

        var biggestSkill:SkillData = null;

        for(skill in skills){
            if(biggestSkill == null || pointsPerSkill.get(skill) > pointsPerSkill.get(biggestSkill)){
                biggestSkill = skill;
            }
        }

        pointsPerSkill.set(biggestSkill, Std.int(pointsPerSkill.get(biggestSkill) * (2 + (1.5 * (unit.level / Constants.maxLevel)))));
        
        return advantages;
    }

    function getFinalDecision(availableSkills:Array<SkillData>, advantage:Map<SkillData, GridSpace>):UnitAIDecision
    {        
        var range:Int = 0;
        var skillDatas:Array<Array<Dynamic>> = []; // skill data, low, high

        for(skill in availableSkills){
            var mult:Float = 1;

            switch(skill.type){
                case "damage":
                    mult = unit.data.ai_damage;
                case "healing":
                    mult = unit.data.ai_healing;
                case "debuff":
                    mult = unit.data.ai_debuff;
                case "buff":
                    mult = unit.data.ai_buff;
                default:
                    //
            }

            var amount:Int = Std.int(pointsPerSkill.get(skill) * mult);

            skillDatas.push([skill, range, range + amount]);
            
            range += amount;
        }

        var decision:Int = FlxG.random.int(0, range);

        for (skill in skillDatas)
		{
			if (decision >= skill[1] && decision < skill[2])
			{
                var skillAdvantage = advantage.get(skill[0]);

				return({skillData: skill[0], unit: unit, grid: skillAdvantage.grid, position: skillAdvantage.position});
			}
		}

        var random = FlxG.random.int(0, availableSkills.length - 1);

        var skillAdvantage = advantage.get(availableSkills[random]);

		return({skillData: availableSkills[random], unit: unit, grid: skillAdvantage.grid, position: skillAdvantage.position});
    }
}
//made with grok