package overworld.playermenu.pages.items;

class PlayerMenuPageItems extends PlayerMenuPage
{
    var menu:ItemsMenu;

    public function new(playerMenu:PlayerMenu):Void{
        super(playerMenu, "items");
        
        makeBg(950, 550);

        menu = new ItemsMenu(bg.bgCenter, false);
        add(menu);
    }
    
    override function update(elapsed:Float):Void{ 
        super.update(elapsed);   
        
        if(CtControls.checkInput("cancel", JUSTPRESSED)){
            CtMenuManager.playUISound(Constants.sfx_ui_back);
            playerMenu.removePage("items");
        }        
    }
    
    override function openPage(xPos:Int):Void{
        super.openPage(xPos);

        menu.openMenu();
    }
    
    override function setActivePage():Void{
        super.setActivePage();

        menu.activate();
    }
    
    override function removeActivePage():Void{
        super.removeActivePage();

        menu.deactivate();
    }
}