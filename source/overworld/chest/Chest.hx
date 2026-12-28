package overworld.chest;

class Chest extends Interactable
{
	var name:String;
	var preItems:Array<String> = [];
	var saveTag:String;

	var data:ChestData;


	public function new(name:String, preItems:String, saveTag:String, x:Float, y:Float, tag:String):Void
	{
        super();

		this.name = name;
		this.preItems = getItemsFromString(preItems);
		this.saveTag = saveTag;

		data = Registry.get(ChestData, name);
		
		addManually(x, y, 16, 16, INTERACT, tag);
		
		createFromSparrow(Constants.chestGraphicPath + data.graphic + ".png", Constants.chestGraphicPath + data.graphic + ".xml");
        animation.addByPrefix("open", "open", 1);
        animation.addByPrefix("closed", "closed", 0);
		resize(Constants.overworldPixelScale);
        antialiasing = false;
        visible = true;

		configChest();

		postTriggerSignal.add(function():Void{
			if(!Save.openedChests.contains(saveTag)){
				Save.openedChests.push(saveTag);
			}

			if(data.openSound != ""){
				CtSound.play(Constants.chestOpenSoundPath + data.openSound + ".ogg");
			}

			configChest();
		});
	}

	override function update(elapsed:Float):Void
	{
		super.update(elapsed);
	}

	function configChest():Void{
		var opened:Bool = Save.openedChests.contains(saveTag);

		if(opened){
			animation.play("open");

			items = [];
			dialogue = "general/chest/dialogue_chest_" + data.emptyDialogue;
		} else {
			animation.play("closed");

			items = preItems;
			dialogue = "";
		}
	}

	public static function getItemsFromString(str:String):Array<String>
	{
		if(str == null) return [];

		var list:Array<String> = [];

		for(item in str.split("_")){
			if(Items.getListOfItems().contains(item)) list.push(item);
		}
		return list;
	}

	public static function generateChestDialogue(items:Array<String>):String
	{
		var itemMap:Map<String, Int> = [];
		var itemList:Array<String> = [];

		for(item in items){
			if(!itemList.contains(item)) itemList.push(item);

			if(itemMap.exists(item)){
				itemMap.set(item, itemMap.get(item) + 1);
			} else {
				itemMap.set(item,  1);
			}
		}

		var baseMessage:String = "You got";

		for(i in 0...itemList.length){
			var last:Bool = i == itemList.length - 1;
			var data:ItemData = cast Registry.get(ItemData, itemList[i]);
			
			var amount:Int = itemMap.get(itemList[i]);
			var amountText:String = data.single ? "" : (amount > 1 ? Std.string(amount) + " " : "a ");
			var amountSuffix:String = amount > 1 ? "s" : "";

			var colorStart:String = "";
			var colorEnd:String = "";

			if(data.categories.contains("Key")){
				colorStart = "[[ITEMKEY]]";
				colorEnd = "[[ENDITEMKEY]]";
			} else {
				colorStart = "[[ITEMBASIC]]";
				colorEnd = "[[ENDITEMBASIC]]";
			}

			var itemName:String = amountText + colorStart + data.name + amountSuffix + colorEnd;

			if(last && i == 0){ // single
				baseMessage += " " + itemName + "."; 
			} else {
				if(last){
					baseMessage += " and " + itemName + ".";
				} else {
					baseMessage += " " + itemName + ",";
				}
			}
		}

		return baseMessage;
	}
}