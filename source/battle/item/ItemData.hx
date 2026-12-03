package battle.item;

class ItemData extends CtJsonLoader
{
    public var id:String;

    public var name:String;

    public var usableInBattle:Bool;
    public var description:String;
    
    public var usableInOverworld:Bool;
    public var owDescription:String;
    public var owUses:Int;

    public var owHp:Int;
    public var owMp:Int;

    public var smallIcon:String;
    public var bigIcon:String;

    public var categories:Array<String> = [];

    public var selectType:String;

	public var range:SkillRange;

	public var effects:SkillEffects;

    public var single:Bool = false; // if true you can only have one of this item

    public var sort:Int;

    public function new(id:String){
        this.id = id;
                
        super(Constants.itemDataPath + id + '.json', Constants.itemDataPath + 'hamandcheese.json');

        this.name = data.name ?? "";

        this.usableInBattle = data.usableInBattle ?? false;
        this.description = data.description ?? "";

        this.usableInOverworld = data.usableInOverworld ?? false;
        this.owDescription = data.owDescription ?? "";
        this.owUses = Std.int(FlxMath.bound(data.owUses, 1)) ?? 1;

        this.owHp = Std.int(FlxMath.bound(data.owHp, 0)) ?? 0;
        this.owMp = Std.int(FlxMath.bound(data.owMp, 0)) ?? 0;

        this.smallIcon = data.smallIcon ?? "";
        this.bigIcon = data.bigIcon ?? "";

        this.categories = data.categories ?? cast [];
        this.categories.insert(0, "All");

        this.selectType = data.selectType ?? "";

        this.effects = SkillData.mapSkillEffects(data);
		this.range = SkillData.mapSkillRange(data);

        this.single = data.single ?? false;

        this.sort = Std.int(FlxMath.bound(data.sort, 0)) ?? 0;
    }
}