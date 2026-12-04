package overworld.chest;

class ChestData extends CtJsonLoader
{
    var id:String;
    
    public var name:String;
    public var graphic:String;

    public var emptyDialogue:String;

    public var openSound:String;

    public function new(id:String){
        this.id = id;
        
        super(Constants.chestDataPath + id + '.json', Constants.chestDataPath + 'placeholder.json');
        
        this.name = data.name;
        this.graphic = data.graphic;

        this.emptyDialogue = data.emptyDialogue ?? "placeholder";

        this.openSound = data.openSound ?? "";
    }
}