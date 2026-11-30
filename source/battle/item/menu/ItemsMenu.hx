package battle.item.menu;

class ItemsMenu extends FlxSpriteGroup
{
    var itemTexts:FlxSpriteGroup;
    var itemTextsMap:Map<String, ItemTab> = [];

    var curItems:Array<String> = [];

    var cursor:Cursor;
    var menuManager:CtMenuManager;

    var bg:CtSprite;

    public function new(bg:CtSprite){
        super();

        this.bg = bg;

        createTexts();
        setupMenu();
        updateAvailableItems("all");
    }

    override function update(elapsed):Void{
        super.update(elapsed);

        updateTabPositions();

        menuManager.update();
    }

    /**
     * Create texts for every item. Most of them won't be used but they should still be created to avoid stuttering
    **/
    function createTexts():Void{
        itemTexts = new FlxSpriteGroup();
        add(itemTexts);

        for(item in Items.getListOfItems()){
            var text = new ItemTab(item, bg);
            text.kill();
            itemTexts.add(text);

            itemTextsMap.set(item, text);
        }
    }

    function setupMenu():Void{
        menuManager = new CtMenuManager();
		cursor = new Cursor(Constants.cursorArrowGraphic);
		add(menuManager.addCursor(cursor, 80, false, true));            
    }

    function updateAvailableItems(category:String):Void{
        //reset stuff first
        menuManager.setMenuOptions([[]]);

        for(item in itemTexts.members){
            item.kill();
        }

        //add current items
        var options:Array<Array<CtMenuOption>> = [];

        curItems = getItemsInCategory(category);

        for(item in curItems){
            var tab:ItemTab = cast itemTextsMap.get(item);
            tab.adjustQuantity();
            tab.revive();
            options.push([{sprite: tab.tabbg, cursorDirection: LEFT}]);
        }

        menuManager.setMenuOptions(options, true);
    }

    function updateTabPositions(snap:Bool = false):Void{
        var counter:Int = 0;

         for(item in curItems){
            var text:ItemTab = cast itemTextsMap.get(item);

            if(!text.alive) return;

            var target = counter - menuManager.curRack;
            text.tabbg.lerpManager.targetPosition.y = (target * FlxG.height / 8) + FlxG.height / 2 - text.tabbg.height / 2;

            if(snap){
                text.tabbg.lerpManager.snap();
            }

            counter += 1;
        }
    }

    function getItemsInCategory(category:String):Array<String>
    {
        var trueList:Array<String> = [];

        var list = Items.getListOfAvailableItems();

        for(item in list){
            var data:ItemData = Registry.get(ItemData, item);
            if(data.categories.contains(category)){
                trueList.push(item);
            }
        }

        return trueList;
    }

    public function openMenu():Void{
        updateAvailableItems("All");
        updateTabPositions(true);
    }

    public function activate():Void{
        menuManager.enable();
    }

    public function deactivate():Void{
        menuManager.disable();
    }
}