package config;

typedef Option = 
{
   var base:OptionBase;
   var type:OptionType;

   // Bool
   var ?boolDefaultValue:Bool;

   // Int
   var ?intMinValue:Int;
   var ?intMaxValue:Int;
   var ?intIncreaseValue:Int;
   var ?intDefaultValue:Int;

   // String
   var ?stringPossibleValues:Array<String>;
   var ?stringDefaultValue:Int;

   // On change
   var ?onChange:Dynamic->Void;
}