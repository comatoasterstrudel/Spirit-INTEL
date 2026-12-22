package battle.skills;

class SkillData extends CtJsonLoader
{
    public var id:String = "";
    
    public var name:String;
    public var description:String;
    
    public var iconGraphic:String;
    
	public var selectType:String;

	public var range:SkillRange;

	public var effects:SkillEffects;
	
	public var type:String = "";

	public var mpCost:Int;

	public final types:Array<String> = [
		"damage",
		"healing",
		"debuff",
		"buff",
		"na"
	];

	// PHYSICAL vs SPIRITUAL
	public var damageType:String = "";
	public var damageTypes:Array<String> = [
		"physical",
		"spiritual"
	];

	public var allowEmptySpaces:Bool;

    public function new(id:String){
        this.id = id;
                
        super(Constants.skillDataPath + id + '.json', Constants.skillDataPath + 'stab.json');
        
        this.name = data.name;
        this.description = data.description;
        
        this.iconGraphic = data.iconGraphic;

		this.selectType = data.selectType ?? "";

		if(types.contains(data.type)){
			this.type = data.type;
		} else {
			this.type = "na";
		}

		if(damageTypes.contains(data.damageType)){
			this.damageType = data.damageType;
		} else {
			this.damageType = "physical";
		}
		 
		effects = mapSkillEffects(data);

		range = mapSkillRange(data);

		this.mpCost = data.mpCost == null ? 0 : data.mpCost;

		this.allowEmptySpaces = data.allowEmptySpaces == null ? false : data.allowEmptySpaces;
	}

	public static function mapSkillEffects(data:Dynamic):SkillEffects
	{
		var thing:Array<StatusParams> = [];

		if(data.effects == null) return {
			eff_damage: 0, 
			eff_heal: 0, 
			eff_mpheal: 0, 
			eff_statuses: thing, 
			eff_hpleech: 0,
			eff_exactdamage: 0
		};
		
		var effects:SkillEffects = {
			eff_damage: data.effects.eff_damage ?? 0,
			eff_heal: data.effects.eff_heal ?? 0,
			eff_mpheal: data.effects.eff_mpheal ?? 0,
			eff_statuses: StatusEffect.mapStatusParams(data.effects.eff_statuses) ?? thing,
			eff_hpleech: data.effects.eff_hpleech == null ? 0 : data.effects.eff_hpleech,
			eff_exactdamage: data.effects.eff_exactdamage ?? 0,
		};

		return effects;
	}

	public static function mapPassiveSkillEffects(data:Dynamic):PassiveSkillEffects
	{		
		if(data.passiveEffects == null) return {eff_damageDealt: 0, eff_damageTaken: 0};

		var effects:PassiveSkillEffects = {
			eff_damageDealt: data.passiveEffects.eff_damageDealt == null ? 0 : data.passiveEffects.eff_damageDealt,
			eff_damageTaken: data.passiveEffects.eff_damageTaken == null ? 0 : data.passiveEffects.eff_damageTaken,
		};

		return effects;
	}

	public static function mapSkillRange(data:Dynamic):SkillRange
	{		
		if(data.range == null) return {rangeX: 1, rangeY: 1};
		
		var range:SkillRange = {
			rangeX: data.range.rangeX ?? 1,
			rangeY: data.range.rangeY ?? 1,
		};

		return range;
	}
}