package config;

class Config
{
    public static var options:Map<String, Option> = [];
    public static var optionValues:Map<String, Dynamic> = [];

    public static function initOptions():Void{
        options = [];

        addBoolOption({id: "bool", name: "Bool Option", description: "I am a bool option"}, true);
        addIntOption({id: "int", name: "Int Option", description: "I am an int option"}, 0, 10, 1, 1);
        addStringOption({id: "string", name: "String Option", description: "I am a string option"}, ["Option 1", "Option 2"], 0);
    }

    // ADDING

    public static function addBoolOption(base:OptionBase, defaultOption:Bool):Void{
        options.set(base.id, {
            base: base, 
            type: BOOL, 
            boolDefaultValue: defaultOption,
        });
    }

    public static function addIntOption(base:OptionBase, minValue:Int, maxValue:Int, increaseValue:Int, defaultOption:Int):Void{
        options.set(base.id, {
            base: base, 
            type: INT,
            intMinValue: minValue,
            intMaxValue: maxValue,
            intIncreaseValue: increaseValue,
            intDefaultValue: defaultOption,
        });
    }

    public static function addStringOption(base:OptionBase, possibleValues:Array<String>, defaultValue:Int):Void{
        options.set(base.id, {
            base: base, 
            type: STRING,
            stringPossibleValues: possibleValues,
            stringDefaultValue: defaultValue,
        });
    }

    // CHECKING

    public static function checkBoolOption(id:String):Bool{
        var result = optionValues.get(id);

        if(result is Bool) return result else return null;
    }

    public static function checkIntOption(id:String):Int{
        var result = optionValues.get(id);

        if(result is Int) return result else return null;
    }

    public static function checkStringOption(id:String):String{
        var result = optionValues.get(id);

        if(result is Int) return options.get(id).stringPossibleValues[result] else return null;
    }
    
    // SETTING

}