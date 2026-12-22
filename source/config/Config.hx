package config;

class Config
{
    public static var optionList:Array<String> = [];
    public static var options:Map<String, Option> = [];
    public static var optionValues:Map<String, Dynamic> = [];

    // INIT 

    public static function initOptions():Void{
        optionList = [];
        options = [];

        addStringOption({id: "colorblind", name: "Ally/Enemy Colors"}, ["Lime/Red", "Blue/Orange"], 0);

        addBoolOption({id: "fullscreen", name: "Fullscreen"}, false, function(val):Void{
            FlxG.fullscreen = val;
        });

        addBoolOption({id: "autopause", name: "Auto Pause"}, true, function(val):Void{
            FlxG.autoPause = val;
        });
    }

    // ADDING

    public static function addBoolOption(base:OptionBase, defaultOption:Bool, ?onChange:Dynamic->Void):Void{
        optionList.push(base.id);
        options.set(base.id, {
            base: base, 
            type: BOOL, 
            boolDefaultValue: defaultOption,
            onChange: onChange
        });
    }

    public static function addIntOption(base:OptionBase, minValue:Int, maxValue:Int, increaseValue:Int, defaultOption:Int, ?onChange:Dynamic->Void):Void{
        optionList.push(base.id);
        options.set(base.id, {
            base: base, 
            type: INT,
            intMinValue: minValue,
            intMaxValue: maxValue,
            intIncreaseValue: increaseValue,
            intDefaultValue: defaultOption,
            onChange: onChange
        });
    }

    public static function addStringOption(base:OptionBase, possibleValues:Array<String>, defaultValue:Int, ?onChange:Dynamic->Void):Void{
        optionList.push(base.id);
        options.set(base.id, {
            base: base, 
            type: STRING,
            stringPossibleValues: possibleValues,
            stringDefaultValue: defaultValue,
            onChange: onChange
        });
    }

    // CHECKING

    public static function checkBoolOption(id:String):Null<Bool>{
        var result = optionValues.get(id);

        if(result is Bool) return result else return null;
    }

    public static function checkIntOption(id:String):Null<Int>{
        var result = optionValues.get(id);

        if(result is Int) return result else return null;
    }

    public static function checkStringOption(id:String):Null<String>{
        var result = optionValues.get(id);

        if(result is Int) return options.get(id).stringPossibleValues[result] else return null;
    }
    
    // SETTING

    public static function setOption(id:String, val:Dynamic):Void{
        optionValues.set(id, val);

        var option = options.get(id);

        if(option.onChange != null) option.onChange(val);
    }

    // SAVE

    public static function reset():Void{
        for(i in optionList){
            var option = options.get(i);

            switch(option.type){
                case INT:
                    setOption(i, options.get(i).intDefaultValue);
                case BOOL:
                    setOption(i, options.get(i).boolDefaultValue);
                case STRING:
                    setOption(i, options.get(i).stringDefaultValue);
            }
        }
    }

    public static function save():Void{
        var save = new FlxSave();
		save.bind(Constants.configFileName);

        save.data.saveCreated = true;

		save.data.optionValues = new Map<String, Dynamic>();

        for (id => value in optionValues){
            save.data.optionValues.set(id, value);
        }

        save.flush();
    }

    public static function load():Void{
        reset();

        var save = new FlxSave();
		save.bind(Constants.configFileName);

        if (save.data.saveCreated == null)
		{
			Save.saveConfig();
		}

        var savedValues = save.data.optionValues;

        if(savedValues != null){
            for(i in optionList){
                if(savedValues.exists(i)){
                    setOption(i, savedValues.get(i));
                }
            }
        }
    }
}