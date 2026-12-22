package overworld.playermenu.pages.items;

class PlayerMenuPageItems extends PlayerMenuPage
{
    var itemTexts:FlxSpriteGroup;
    var itemTextsMap:Map<String, ItemTab> = [];

    var curItems:Array<String> = [];

    var cursor:Cursor;
    var menuManager:CtMenuManager;

    var menuManagerHoriz:CtMenuManager;

    var curCategory:String = "All";

    // right side
    var rightBg:CtSprite;
    var realRightBg:CtSprite;
    var topRight:CtSprite;
    var itemIcon:CtSprite;
    var itemIconShadow:CtSprite;
    var itemName:CtText;
    var inBattleText:CtText;
    var notBattleText:CtText;

    // top
    var topBg:CtSprite;
    var topTexts:Array<CtText> = [];
    var arrowL:CtSprite;
    var arrowR:CtSprite;

    var inBattle:Bool;

    // ahh
    var noItemsText:CtText;

    public var exitSignal = new FlxSignal();
    public var clickSignal = new FlxTypedSignal<String->Void>();

    public function new(playerMenu:PlayerMenu, inBattle:Bool = false):Void{
        super(playerMenu, "items");
        
        this.inBattle = inBattle;

        makeBg(950, 550);

        // ok item menu here

        setupMenu();

        createTexts();

        // top
        topBg = new CtSprite().createColorBlock(630, 57, FlxColor.GRAY.getLightened(.1));
        topBg.alpha = .95;
        add(topBg);

        createTopTexts();

        arrowL = new CtSprite().createFromImage(Constants.itemMenuArrowPath);
        arrowL.antialiasing = false;
        add(arrowL);

        arrowR = new CtSprite().createFromImage(Constants.itemMenuArrowPath);
        arrowR.antialiasing = false;
        arrowR.flipX = true;
        add(arrowR);

        // right side
        rightBg = new CtSprite().createColorBlock(434, 630, FlxColor.RED);
        rightBg.visible = false; // just for positioning
        add(rightBg);

        realRightBg = new CtSprite().createFromImage(Constants.itemMenuBgPath);
        realRightBg.antialiasing = false;
        add(realRightBg);

        topRight = new CtSprite().createFromImage(Constants.itemMenuTopRightPath);
        topRight.antialiasing = false;
        add(topRight);

        itemIconShadow = new CtSprite();
        itemIconShadow.antialiasing = false;
        itemIconShadow.alpha = .6;
        add(itemIconShadow);

        itemIcon = new CtSprite();
        itemIcon.antialiasing = false;
        add(itemIcon);

        itemName = new CtText();
        itemName.setFormat(Constants.fontName, 45, FlxColor.WHITE, CENTER, SHADOW, FlxColor.GRAY.getDarkened(.5));
        itemName.borderSize = 3;
        itemName.antialiasing = false;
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

        noItemsText = new CtText(0,0,"(No Items in this category..)");
        noItemsText.setFormat(Constants.fontName, 25, FlxColor.GRAY);
        noItemsText.alpha = .5;
        noItemsText.kill();
        noItemsText.antialiasing = false;
        add(noItemsText);

        updateAvailableItems(curCategory);

        updateSprPositions();
    }
    
    override function update(elapsed:Float):Void{ 
        super.update(elapsed);   
        
        updateTabPositions();
        updateSprPositions();

        menuManager.update();
        menuManagerHoriz.update();

        if(activePage && CtControls.checkInput("cancel", JUSTPRESSED)){
            CtMenuManager.playUISound(Constants.sfx_ui_back);
            if(playerMenu != null) playerMenu.removePage("items");
            exitSignal.dispatch();
        }        
    }
    
    /**
     * Create texts for every item. Most of them won't be used but they should still be created to avoid stuttering
    **/
    function createTexts():Void{
        itemTexts = new FlxSpriteGroup();
        add(itemTexts);

        for(item in Items.getListOfItems()){
            var text = new ItemTab(item, bg.bgCenter);
            text.kill();
            itemTexts.add(text);

            itemTextsMap.set(item, text);
        }
    }

    function createTopTexts():Void{
        var categories:Array<String> = ["All"];

        for(category in Constants.itemCategories){
            if(category == "Key" && inBattle) continue;
            
            categories.push(category);
        }

        var options:Array<CtMenuOption> = [];

        for(category in categories){
            var text = new CtText(0,0,category);
            text.setFormat(Constants.fontName, 33, FlxColor.BLACK, SHADOW, FlxColor.GRAY.getDarkened(.5));
            text.updateHitbox();
            text.antialiasing = false;
            add(text);

            topTexts.push(text);

            options.push({sprite: text, hoverFunction: function(f):Void{
                if(!text.visible){
                    text.visible = true;
                    updateAvailableItems(category);
                    updateTabPositions(true);
                    menuManager.updateCursorWithOption(menuManager.menuOptions[menuManager.curRack][menuManager.curSelected]);
                }
            }, nonHoverFunction: function(f):Void{
                text.visible = false;
            }});
        }

        menuManagerHoriz.setMenuOptions([options]);
    }

    function setupMenu():Void{
        menuManager = new CtMenuManager();
		cursor = new Cursor(Constants.cursorArrowGraphic);
		add(menuManager.addCursor(cursor, 80, false, true));  
        
        menuManagerHoriz = new CtMenuManager();
        menuManagerHoriz.disableLooping = true;
    }

    function updateAvailableItems(category:String):Void{
        curCategory = category;
        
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
            options.push([{sprite: tab.tabbg, cursorDirection: LEFT, 
                hoverFunction: function(f):Void{
                    updateRightSide(item);
                },
                clickFunction: function(f):Void{
                    if(!inBattle && cast(Registry.get(ItemData, item), ItemData).usableInOverworld){
                        playerMenu.page_unitselectoritem.item = item;
                        playerMenu.addPage("unitselectoritem");
                    }

                    if(!noItemsText.alive) clickSignal.dispatch(item); // holy jank LOL
                }
            }]);
        }

        menuManager.setMenuOptions(options, true);

        if(menuManagerHoriz.curSelected == 0){
            arrowL.kill();
        } else {
            arrowL.revive();
        }

        if(menuManagerHoriz.curSelected == menuManagerHoriz.menuOptions[0].length - 1){
            arrowR.kill();
        } else {
            arrowR.revive();
        }

        var rightSprites = [itemIcon, itemIconShadow, itemName, inBattleText, notBattleText];

        if(curItems.length == 0){
            cursor.visible = false;

            for(i in rightSprites) {
                if(i != null) i.kill();
            }

            noItemsText.revive();
        } else {
            cursor.visible = true;

            for(i in rightSprites) {
                if(i != null) i.revive();
            }

            noItemsText.kill();
        }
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
            
            text.updatePositions();
        }
    }

    function updateSprPositions():Void{
        // top
        topBg.setPosition(bg.bgCenter.x - 30, bg.bgCenter.y - 20);
        
        for(text in topTexts){
            CtUtil.centerSpriteOnSprite(text, topBg, true, true);
        }

        CtUtil.centerSpriteOnSprite(arrowL, topBg, true, true);
        arrowL.x -= 200;

        CtUtil.centerSpriteOnSprite(arrowR, topBg, true, true);
        arrowR.x += 200;

        // right side
        CtUtil.centerSpriteOnSprite(rightBg, bg.bgCenter, false, true);
        rightBg.x = bg.bgCenter.x + bg.bgCenter.width - rightBg.width + 60;

        CtUtil.centerSpriteOnSprite(itemIcon, rightBg, true, false);
        itemIcon.y = rightBg.y + 40;

        itemIconShadow.setPosition(itemIcon.x, itemIcon.y + 15);

        CtUtil.centerSpriteOnSprite(itemName, rightBg, true, false);
        itemName.y = itemIcon.y + itemIcon.height + 60;

        CtUtil.centerSpriteOnSprite(inBattleText, rightBg, true, false);
        inBattleText.y = rightBg.y + 360;

        if(notBattleText != null){
            CtUtil.centerSpriteOnSprite(notBattleText, rightBg, true, false);
            notBattleText.y = rightBg.y + 470;
        }

        CtUtil.centerSpriteOnSprite(realRightBg, bg.bgCenter, false, true);
        realRightBg.x = bg.bgCenter.x + bg.bgCenter.width - realRightBg.width + 20;
        realRightBg.y += 6;

        topRight.setPosition(bg.bgCenter.x + bg.bgCenter.width, bg.bgCenter.y - topRight.height);

        CtUtil.centerSpriteOnSprite(noItemsText, topBg, true, false);
        CtUtil.centerSpriteOnSprite(noItemsText, bg.bgCenter, false, true);
    }

    function updateRightSide(item:String):Void{
        var data:ItemData = cast Registry.get(ItemData, item);

        var graphic = data.bigIcon;

        if(Assets.exists(Constants.itemBigIconPath + graphic + ".png")){
            itemIcon.createFromImage(Constants.itemBigIconPath + graphic + ".png");
        } else {
            itemIcon.createFromImage(Constants.itemBigIconPath + "placeholder.png");
        }

        itemIconShadow.loadGraphicFromSprite(itemIcon);
        itemIconShadow.color = FlxColor.BLACK;

        itemName.text = data.name;

        var prefix:String = data.usableInBattle ? "[[GRAY]]In Battle[[GRAY]]\n" : "\n";

        inBattleText.text = prefix + data.description;

        if(notBattleText != null){
            if(data.usableInOverworld){
                notBattleText.text = "[[GRAY]]Outside of Battle[[GRAY]]\n" + data.owDescription;
                notBattleText.visible = true;
            } else {
                notBattleText.visible = false;
            }
        }

        for(text in [inBattleText, notBattleText]){
            if(text == null) continue;
            text.applyMarkup(text.text, [
                new FlxTextFormatMarkerPair(new FlxTextFormat(0xFF0026FF), "[[GRAY]]")
            ]);
        }

        updateSprPositions();
    }

    function getItemsInCategory(category:String):Array<String>
    {
        var trueList:Array<String> = [];

        var list = inBattle ? Items.getListOfAvailableBattleItems() : Items.getListOfAvailableItems();

        for(item in list){
            var data:ItemData = Registry.get(ItemData, item);
            if(data.categories.contains(category)){
                trueList.push(item);
            }
        }

        return Items.sortListOfItems(trueList);
    }

    override function openPage(xPos:Int):Void{
        super.openPage(xPos);
    }
    
    override function setActivePage():Void{
        super.setActivePage();

        updateAvailableItems(curCategory);
        updateTabPositions(true);

        if(menuManager.menuOptions.length > 0){
            new FlxTimer().start(0.0001, function(f):Void{
                menuManager.enable();
                menuManagerHoriz.enable();
            });
        }
    }
    
    override function removeActivePage():Void{
        super.removeActivePage();

        menuManager.disable();
        menuManagerHoriz.disable();
    }
}