package extractors
{
   public class ItemExtractor extends BaseItemExtractor
   {
      
      public static const MOD_NAME:String = "Invent-O-Matic-Extractor";
      
      public function ItemExtractor(secureTrade:Object)
      {
         super(secureTrade,MOD_NAME,Version.ITEM_EXTRACTOR);
      }
      
      override public function buildOutputObject() : Object
      {
         var outputObject:Object = super.buildOutputObject();
         var characterInfoData:Object = GameApiDataExtractor.getCharacterInfoData();
         var accountInfoData:Object = GameApiDataExtractor.getAccountInfoData();
         var charInventory:Object = {};
         charInventory.playerInventory = this.playerInventory;
         charInventory.stashInventory = this.stashInventory;
         charInventory.AccountInfoData = {"name":accountInfoData.name};
         charInventory.CharacterInfoData = {
            "name":characterInfoData.name,
            "level":characterInfoData.level
         };
         if(_verboseOutput)
         {
            charInventory.fullGameData = GameApiDataExtractor.getFullApiData(this._apiMethods);
         }
         outputObject.characterInventories = {};
         outputObject.characterInventories[characterInfoData.name] = charInventory;
         return outputObject;
      }
      
      override public function isValidMode(mode:uint) : Boolean
      {
         return true;
      }
      
      override public function getInvalidModeMessage() : String
      {
         return "Please, use this function only in your stash box.";
      }
   }
}

