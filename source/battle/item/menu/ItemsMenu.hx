package battle.item.menu;

class ItemsMenu extends FlxSpriteGroup
{
    var itemTexts:FlxSpriteGroup;
    var itemTextsMap:Map<String, ItemTab> = [];

    var curItems:Array<String> = [];

    var cursor:Cursor;
    var menuManager:CtMenuManager;

    var rightBg:CtSprite;
    var itemIcon:CtSprite;
    var itemName:CtText;
    var inBattleText:CtText;
    var notBattleText:CtText;

    var bg:CtSprite;
    var inBattle:Bool;

    public function new(bg:CtSprite, inBattle:Bool){
        super();

        this.bg = bg;
        this.inBattle = inBattle;

        rightBg = new CtSprite().createFromImage(Constants.itemMenuBgPath);
        rightBg.alpha = .6;
        add(rightBg);

        itemIcon = new CtSprite();
        itemIcon.antialiasing = false;
        add(itemIcon);

        itemName = new CtText();
        itemName.setFormat(Constants.fontName, 35, FlxColor.WHITE);
        add(itemName);

        inBattleText = new CtText();
        inBattleText.setFormat(Constants.fontName, 25, FlxColor.WHITE);
        inBattleText.fieldWidth = 250;
        add(inBattleText);

        if(!inBattle){
            notBattleText = new CtText();
            notBattleText.setFormat(Constants.fontName, 25, FlxColor.WHITE);
            notBattleText.fieldWidth = 250;
            add(notBattleText);
        }

        createTexts();
        setupMenu();
        updateAvailableItems("all");

        updateSprPositions();
    }

    override function update(elapsed):Void{
        super.update(elapsed);

        updateTabPositions();
        updateSprPositions();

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
            options.push([{sprite: tab.tabbg, cursorDirection: LEFT, hoverFunction: function(f):Void{
                updateRightSide(item);
            }}]);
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

    function updateSprPositions():Void{
        CtUtil.centerSpriteOnSprite(rightBg, bg, false, true);
        rightBg.x = bg.x + bg.width - rightBg.width + 30;

        CtUtil.centerSpriteOnSprite(itemIcon, rightBg, true, false);
        itemIcon.y = rightBg.y + 80;

        CtUtil.centerSpriteOnSprite(itemName, rightBg, true, false);
        itemName.y = itemIcon.y + itemIcon.height + 10;

        CtUtil.centerSpriteOnSprite(inBattleText, rightBg, true, false);
        inBattleText.y = rightBg.y + 340;

        CtUtil.centerSpriteOnSprite(notBattleText, rightBg, true, false);
        notBattleText.y = rightBg.y + 450;
    }

    function updateRightSide(item:String):Void{
        var data:ItemData = cast Registry.get(ItemData, item);

        var graphic = data.bigIcon;

        if(Assets.exists(Constants.itemBigIconPath + graphic + ".png")){
            itemIcon.createFromImage(Constants.itemBigIconPath + graphic + ".png");
        } else {
            itemIcon.createFromImage(Constants.itemBigIconPath + "placeholder.png");
        }

        itemName.text = data.name;

        inBattleText.text = "[[GRAY]]In Battle[[GRAY]]\n" + data.description;

        if(notBattleText != null){
            if(data.usableInOverworld){
                notBattleText.text = "[[GRAY]]Outside of Battle[[GRAY]]\n" + data.owDescription;
                notBattleText.revive();
            } else {
                notBattleText.kill();
            }
        }

        for(text in [inBattleText, notBattleText]){
            if(text == null) continue;
            text.applyMarkup(text.text, [
                new FlxTextFormatMarkerPair(new FlxTextFormat(0xFF0018A0), "[[GRAY]]")
            ]);
        }

        updateSprPositions();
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