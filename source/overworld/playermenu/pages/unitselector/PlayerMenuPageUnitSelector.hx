package overworld.playermenu.pages.unitselector;

class PlayerMenuPageUnitSelector extends PlayerMenuPage
{
    var tabs:FlxSpriteGroup;
    var tabArray:Array<UnitSelectorTab> = [];

    var totalTabs:Map<String, UnitSelectorTab> = [];

    var unlockedUnits:Array<String> = [];

    var menuManager:CtMenuManager;
    var cursor:Cursor;

    var items:Bool = false;
    public var item:String = "";
    var selectedItems:Array<String> = [];
    var requiredSelections:Int = 0;

    var disablePositions:Bool = false;

    public function new(playerMenu:PlayerMenu, items:Bool = false):Void{
        super(playerMenu, items ? "unitselectoritem" : "unitselector");
        
        this.items = items;

        this.makeBg(500, 600);

        tabs = new FlxSpriteGroup();
        add(tabs);

        #if fillUnitSelector
        unlockedUnits = ["chair", "chair", "chair", "chair", "chair", "chair", "chair", "chair", "chair"];
        #end

        makeTabs();

        initMenu();
    }
    
    override function update(elapsed:Float):Void{
        super.update(elapsed);

        updateTabPositions();

        menuManager.update();
    }

    function makeTabs():Void{
        for(unit in Unit.getListOfPlayableUnits()){
            var tab = new UnitSelectorTab(unit, this, 0, items);
            tabs.add(tab);

            totalTabs.set(unit, tab);
        }
    }

    function setTabs(units:Array<String>):Void{
        // kill all
        for(unit in Unit.getListOfPlayableUnits()){
            var tab = totalTabs.get(unit);
            tab.kill();
        }   

        tabArray = [];

        var counter:Int = 0;

        for(unit in units){
            var tab = totalTabs.get(unit);
            tab.id = counter;
            tab.revive();

            tabArray.push(tab);

            counter ++;
        }

        var menuOptions:Array<Array<CtMenuOption>> = [];

        for(tab in tabArray){
            menuOptions.push([{sprite: tab.baseSprite, cursorDirection: LEFT, 
                cancelFunction: function(f):Void{
                    playerMenu.removePage(items ? "unitselectoritem" : "unitselector");
                }, 
                clickFunction: function(f):Void{
                    if(items){
                        if(selectedItems.contains(tab.unit)){
                            selectedItems.remove(tab.unit);
                        } else {
                            selectedItems.push(tab.unit);
                        }
                        
                        updateItemBgs();

                        if(selectedItems.length >= requiredSelections){
                            useItem();
                        }
                    } else {
                        playerMenu.page_unitstatus.setUnit(tab.unit);
                        playerMenu.addPage("unitstatus");
                    }
                }                
            }]);
        }

        menuManager.setMenuOptions(menuOptions);

        updateTabPositions(true);
    }

    override function openPage(xPos:Int):Void{
        super.openPage(xPos); 
		
		updateTabPositions(true);

        for(tab in tabArray){
            tab.updateValues();
        }
    }
    
    override function setActivePage():Void{
        super.setActivePage();   
		
        disablePositions = false;

        unlockedUnits = Unit.sortListOfUnits(Unit.getListOfUnlockedUnits());
        setTabs(unlockedUnits);

        if(items) configItemUsables();

        new FlxTimer().start(.01, function(f):Void{
            menuManager.enable(items);
        });
    }
    
    override function removeActivePage():Void{
        super.removeActivePage(); 
		
		menuManager.disable();
    }
    
    function initMenu():Void{
        menuManager = new CtMenuManager();
		cursor = new Cursor(Constants.cursorArrowGraphic);
		add(menuManager.addCursor(cursor, 20, false, true));    
    }

    function updateTabPositions(snap:Bool = false):Void{
        if(disablePositions) return;
        
        var counter:Int = 0;

        for(tab in tabArray){
            var target = counter - menuManager.curRack;
            tab.baseSprite.lerpManager.targetPosition.y = (target * FlxG.height / 6) + FlxG.height / 2 - tab.baseSprite.height / 2;

            if(snap){
                tab.baseSprite.lerpManager.snap();
            }

            tab.updatePositions();

            counter += 1;
        }
    }

    function configItemUsables():Void{
        selectedItems = [];
        
        var data:ItemData = Registry.get(ItemData, item);

        requiredSelections = Std.int(FlxMath.bound(data.owUses, 1, unlockedUnits.length));

        updateItemBgs();
    }

    function updateItemBgs():Void{
        for(tab in tabArray){
            if(selectedItems.contains(tab.unit)){
                tab.itemBg.revive();
            } else {
                tab.itemBg.kill();
            }
        }
    }

    function useItem():Void{
        menuManager.disable();

        setTabs(selectedItems);
        
        disablePositions = true;

        var sprites:Array<FlxSprite> = [];

        for(tab in tabArray){
            sprites.push(tab.baseSprite);
        }

        CtUtil.centerGroup(Y, sprites, 40);

        for(tab in tabArray){
            tab.updatePositions();
        }

        // actually do effects

        for(unit in selectedItems){
            var itemData:ItemData = Registry.get(ItemData, item);

            var hpToAdd:Int = itemData.owHp;
            var mpToAdd:Int = itemData.owMp;

            var tab = totalTabs.get(unit);

            Save.savedUnitHP.set(unit, Std.int(FlxMath.bound(Save.savedUnitHP.get(unit) + hpToAdd, null, tab.realUnit.maxHp.value)));
            Save.savedUnitMP.set(unit, Std.int(FlxMath.bound(Save.savedUnitMP.get(unit) + mpToAdd, null, tab.realUnit.maxMp.value)));

            tab.updateValues();
            
            if(hpToAdd > 0){
                var text = new DamageText(tab.hpBar.bar, "+ " + hpToAdd, Constants.color_hp);
                add(text);
            }

            if(mpToAdd > 0){
                var text = new DamageText(tab.mpBar.bar, "+ " + mpToAdd, Constants.color_mp);
                add(text);
            }

            CtSound.play(Constants.sfx_bat_heal);

            Items.removeItem(item);

            new FlxTimer().start(2, function(f):Void{
                playerMenu.removePage("unitselectoritem");
            });
        }
    }
}