package extractors
{
   import Shared.AS3.SecureTradeShared;
   import flash.display.MovieClip;
   import flash.utils.setTimeout;
   import utils.Logger;
   
   public class VendorPriceCheckExtractor extends BaseItemExtractor
   {
      
      public static const MOD_NAME:String = "Invent-O-Matic-Vendor-Extractor";
      
      public function VendorPriceCheckExtractor(secureTrade:Object)
      {
         super(secureTrade,MOD_NAME,Version.VENDOR);
      }
      
      override public function buildOutputObject() : Object
      {
         var outputObject:Object = super.buildOutputObject();
         outputObject.characterInventories = {};
         var charInventory:Object = {};
         charInventory.stashInventory = this.stashInventory;
         charInventory.AccountInfoData = {"name":secureTrade.m_DefaultHeaderText};
         charInventory.CharacterInfoData = {};
         outputObject.characterInventories["priceCheck"] = charInventory;
         return outputObject;
      }
      
      override public function setInventory(parent:MovieClip) : void
      {
         var delay:Number;
         if(!isSfeDefined())
         {
            ShowHUDMessage("SFE cannot be found. Items extraction cancelled.",true);
            Logger.get().error("SFE cannot be found. Items extraction cancelled.");
            return;
         }
         Logger.get().info("Starting gathering items data from stash!");
         delay = populateItemCards(parent,parent.OfferInventory_mc,true,stashInventory);
         setTimeout(function():void
         {
            populateItemCardEntries(stashInventory);
            extractItems();
         },delay);
      }
      
      override public function isValidMode(mode:uint) : Boolean
      {
         return mode === SecureTradeShared.MODE_PLAYERVENDING || mode === SecureTradeShared.MODE_NPCVENDING || mode === SecureTradeShared.MODE_VENDING_MACHINE;
      }
      
      override public function getInvalidModeMessage() : String
      {
         return "Please, use this function only in player\'s vendor!";
      }
   }
}

