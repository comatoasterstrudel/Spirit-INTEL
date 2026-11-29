package battle.item;

class ItemData extends CtJsonLoader
{
    public var id:String;

    public var name:String;
    public var description:String;

    public var selectType:String;

	public var range:SkillRange;

	public var effects:SkillEffects;

    public function new(id:String){
        this.id = id;
                
        super(Constants.itemDataPath + id + '.json', Constants.itemDataPath + 'hamandcheese.json');

        this.name = data.name ?? "";
        this.description = data.description ?? "";

        this.selectType = data.selectType ?? "";

        effects = SkillData.mapSkillEffects(data);
		range = SkillData.mapSkillRange(data);
    }
}