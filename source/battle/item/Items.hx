package battle.item;

class Items
{
    public static var items:Map<String, Int> = [];

    public static function clearItems():Void{
        for(item in getListOfItems()){
            items.set(item, 0);
        }
    }

    public static function addItem(item:String, ?amount:Int = 1):Void{
        var data:ItemData = cast Registry.get(ItemData, item);

        items.set(item, Std.int(FlxMath.bound(items.get(item) + amount, 0, data.single ? 1 : Constants.maxItemCount)));
    }

    public static function removeItem(item:String, ?amount:Int = 1):Void{
        addItem(item, -amount);
    }

    public static function getListOfItems():Array<String>
	{
		return CtUtil.stripTextFromStrings(CtUtil.findFilesInPath(Constants.itemDataFolder, [".json"], false, false), [Constants.itemDataPrefix, ".json"]);
	}

    public static function getListOfAvailableItems():Array<String>
	{
		var list:Array<String> = [];

        for(item in getListOfItems()){
            if(items.get(item) >= 1) list.push(item);
        }

        return list;
	}
}