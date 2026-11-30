package battle.item;

class ItemData extends CtJsonLoader
{
    public var id:String;

    public var name:String;
    public var description:String;

    public var smallIcon:String;
    
    public var categories:Array<String> = [];

    public var selectType:String;

	public var range:SkillRange;

	public var effects:SkillEffects;

    public var single:Bool = false; // if true you can only have one of this item

    public function new(id:String){
        this.id = id;
                
        super(Constants.itemDataPath + id + '.json', Constants.itemDataPath + 'hamandcheese.json');

        this.name = data.name ?? "";
        this.description = data.description ?? "";

        this.smallIcon = data.smallIcon ?? "";
        
        this.categories = data.categories ?? cast [];
        this.categories.insert(0, "All");

        this.selectType = data.selectType ?? "";

        this.effects = SkillData.mapSkillEffects(data);
		this.range = SkillData.mapSkillRange(data);

        this.single = data.single ?? false;
    }
}