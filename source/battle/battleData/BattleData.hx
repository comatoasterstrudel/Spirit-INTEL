package battle.battleData;

class BattleData extends CtJsonLoader
{
	public var id:String;
    
    public var gridSizeX:Int;
    public var gridSizeY:Int;
    
	public var music:String = "";
    
	public var background:String = "";

    public var allyUnits:Array<UnitInfo> = [];
    public var enemyUnits:Array<UnitInfo> = [];

	public var script:Array<String> = [];
    
	public var disableUnitPlacer:Bool = false;
     
    public var unlockableUnits:Array<UnitUnlockInfo> = [];

    public var loadBearingUnit:String = "";

    public var additionalExp:Int;
    public var expMult:Float;

    public var additionalMoney:Float;
    public var moneyMult:Float;

    public function new(id:String){
        this.id = id;
        
		super(Constants.battleDataPath + id + '.json', Constants.battleDataPath + 'test_test.json');
        
        this.gridSizeX = data.gridSizeX;
        this.gridSizeY = data.gridSizeY;
        
		this.music = data.music ?? "";
        
		this.background = data.background ?? "placeholder";
        
        allyUnits = data.allyUnits.map(function(item)
        {
            return {
				id: item.id,
                position: FlxPoint.get(item.x, item.y),
                level: item.level == null ? 1 : item.level,
                tag: item.tag == null ? "" : item.tag
            };
        });
        
        enemyUnits = data.enemyUnits.map(function(item)
        {
            return {
				id: item.id,
                position: FlxPoint.get(item.x, item.y),
                level: item.level == null ? 1 : item.level,
                tag: item.tag == null ? "" : item.tag
            };
        });
		this.script = data.script ?? cast [];
		this.disableUnitPlacer = data.disableUnitPlacer ?? false;

        if(data.unlockableUnits == null){
            unlockableUnits = [];
        } else {
            unlockableUnits = data.unlockableUnits.map(function(item)
            {
                return {
                    id: item.id,
                    chance: item.chance == null ? 100 : item.chance,
                    level: item.level == null ? 1 : item.level
                };
            });
        }

        this.loadBearingUnit = data.loadBearingUnit ?? "";

        this.additionalExp = data.additionalExp ?? 0;
        this.expMult = data.expMult ?? 1;

        this.additionalMoney = data.additionalMoney ?? 0;
        this.moneyMult = data.moneyMult ?? 1;
    }

    public static function isBoss(data:BattleData):Bool
    {
        var allUnits:Array<UnitInfo> = [];

        for(unit in data.allyUnits.concat(data.enemyUnits)){
            if(Registry.get(UnitData, unit.id).isBoss) return true;
        }
        return false;
    }
}