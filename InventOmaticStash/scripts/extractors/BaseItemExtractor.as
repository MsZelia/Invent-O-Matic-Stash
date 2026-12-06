package extractors
{
   import Shared.AS3.Data.FromClientDataEvent;
   import Shared.AS3.Events.*;
   import Shared.GlobalFunc;
   import com.adobe.serialization.json.JSONEncoder;
   import flash.display.MovieClip;
   import flash.events.*;
   import flash.utils.*;
   import utils.*;
   
   public class BaseItemExtractor
   {
      
      protected static var itemCardEntries:Object = {};
      
      protected static var DEFAULT_DELAY:Number = 1000;
      
      protected static var ITEM_CARD_ENTRY_DELAY_STEP:Number = 100;
      
      protected var secureTrade:Object;
      
      protected var playerInventory:Array = [];
      
      protected var stashInventory:Array = [];
      
      protected var version:Number;
      
      protected var modName:String;
      
      protected var _verboseOutput:Boolean = false;
      
      protected var _apiMethods:Array = [];
      
      protected var _additionalItemDataForAll:Boolean = false;
      
      protected var _filterTypes:Array = [];
      
      protected var _extractConfig:*;
      
      public function BaseItemExtractor(secureTrade:Object, name:String, version:Number)
      {
         super();
         this.secureTrade = secureTrade;
         this.modName = name;
         this.version = version;
         GameApiDataExtractor.subscribeInventoryItemCardData(this.onInventoryItemCardDataUpdate);
      }
      
      protected static function toString(data:Object) : String
      {
         return new JSONEncoder(data).getString();
      }
      
      public function getExtractorName() : String
      {
         return this.modName + " v" + this.version;
      }
      
      public function init(extractConfig:Object) : void
      {
         this._verboseOutput = extractConfig.verboseOutput;
         this._apiMethods = extractConfig.apiMethods;
         this._additionalItemDataForAll = extractConfig.additionalItemDataForAll;
         if(extractConfig.types && extractConfig.types.length > 0)
         {
            this._filterTypes = extractConfig.types;
         }
         ITEM_CARD_ENTRY_DELAY_STEP = Parser.parsePositiveNumber(extractConfig.itemCardEntryDelayStep,ITEM_CARD_ENTRY_DELAY_STEP);
         this._extractConfig = extractConfig;
      }
      
      public function setInventory(parent:MovieClip) : void
      {
         var delay:Number;
         this.playerInventory = [];
         this.stashInventory = [];
         if(!this.isSfeDefined())
         {
            this.ShowHUDMessage("SFE cannot be found. Items extraction cancelled.",true);
            Logger.get().error("SFE cannot be found. Items extraction cancelled.");
            return;
         }
         Logger.get().info("Item extractor selected: " + this.modName);
         Logger.get().info("Starting gathering items data from inventory!");
         delay = this.populateItemCards(parent,parent.PlayerInventory_mc,false,this.playerInventory);
         setTimeout(function():void
         {
            var delay2:Number;
            Logger.get().info("Starting gathering items data from stash!");
            delay2 = populateItemCards(parent,parent.OfferInventory_mc,true,stashInventory);
            setTimeout(function():void
            {
               Logger.get().info("Building output object...");
               try
               {
                  populateItemCardEntries(playerInventory);
                  populateItemCardEntries(stashInventory);
                  extractItems();
               }
               catch(e:Error)
               {
                  ShowHUDMessage("Error building output object " + e,true);
                  Logger.get().error("Error building output object " + e);
               }
            },delay2);
         },delay);
      }
      
      protected function populateItemCardEntries(inventory:Array) : void
      {
         inventory.forEach(function(item:Object):void
         {
            if(itemCardEntries[item.serverHandleID])
            {
               item.ItemCardEntries = itemCardEntries[item.serverHandleID].itemCardEntries;
            }
         });
      }
      
      protected function populateItemCards(parent:MovieClip, inventory:SecureTradeInventory, fromContainer:Boolean, output:Array) : Number
      {
         var delay:Number = NaN;
         var inv:Array = inventory.ItemList_mc.List_mc.MenuListData;
         delay = ITEM_CARD_ENTRY_DELAY_STEP;
         inv.forEach(function(item:Object):void
         {
            item.ItemCardEntries = [];
            if(isValidType(item))
            {
               if(Boolean(item.isLegendary) || _additionalItemDataForAll)
               {
                  setTimeout(function():void
                  {
                     var itemCardData:Object = null;
                     try
                     {
                        parent.selectedList = inventory;
                        inventory.Active = true;
                        GameApiDataExtractor.selectItem(item.serverHandleID,fromContainer);
                        itemCardData = GlobalFunc.CloneObject(GameApiDataExtractor.getInventoryItemCardData());
                        itemCardEntries[itemCardData.serverHandleID] = itemCardData;
                        output.push(item);
                     }
                     catch(e:Error)
                     {
                        Logger.get().errorHandler("Error getting data for item " + item.text,e);
                     }
                  },delay);
                  delay += ITEM_CARD_ENTRY_DELAY_STEP;
               }
               else
               {
                  output.push(item);
               }
            }
         });
         return delay + DEFAULT_DELAY;
      }
      
      public function extractItems() : void
      {
         var itemsModIni:Object = null;
         try
         {
            if(!this.isSfeDefined())
            {
               this.ShowHUDMessage("SFE cannot be found. Items extraction cancelled.",true);
               Logger.get().error("SFE cannot be found. Items extraction cancelled.");
               return;
            }
            this.ShowHUDMessage("Starting item extraction!",true);
            Logger.get().info("Starting item extraction!");
            itemsModIni = this.buildOutputObject();
            this.writeData(itemsModIni);
         }
         catch(e:Error)
         {
            ShowHUDMessage("Error extracting items(core): " + e,true);
            Logger.get().error("Error extracting items(core): " + e);
         }
      }
      
      public function set apiMethods(value:Array) : void
      {
         this._apiMethods = value;
      }
      
      public function set additionalItemDataForAll(value:Boolean) : void
      {
         this._additionalItemDataForAll = value;
      }
      
      public function set verboseOutput(value:Boolean) : void
      {
         this._verboseOutput = value;
      }
      
      public function buildOutputObject() : Object
      {
         return {
            "modName":this.modName,
            "version":this.version
         };
      }
      
      public function isSfeDefined() : Boolean
      {
         return this.secureTrade.__SFCodeObj != null && this.secureTrade.__SFCodeObj.call != null;
      }
      
      protected function writeData(data:Object) : void
      {
         var fileName:String;
         var result:*;
         var characterName:String;
         var accountName:String;
         var concatResults:String;
         var sectionFile:String;
         var sectionData:Object;
         try
         {
            if(this.isSfeDefined())
            {
               if(this._extractConfig.useCustomFileName && Boolean(this._extractConfig.customFileNameFormat) && (!this._extractConfig.useCustomFormat || this._extractConfig.customFormat.format == "json"))
               {
                  if(this.secureTrade.__SFCodeObj.modStorage != null)
                  {
                     characterName = GameApiDataExtractor.getCharacterInfoData().name;
                     accountName = GameApiDataExtractor.getAccountInfoData().name;
                     fileName = this._extractConfig.customFileNameFormat.replace("{accountName}",accountName).replace("{charName}",characterName).toLowerCase();
                     if(fileName.indexOf("{storageType}") != -1)
                     {
                        sectionFile = fileName.replace("{storageType}","playerinv").toLowerCase().substr(0,64);
                        sectionData = GlobalFunc.CloneObject(data);
                        delete sectionData.characterInventories[characterName].stashInventory;
                        delete sectionData.characterInventories[characterName].fullGameData;
                        result = this.secureTrade.__SFCodeObj.modStorage.save(sectionFile,toString(sectionData));
                        Logger.get().info("Saving items to " + sectionFile + "! result: " + result);
                        concatResults = result;
                        sectionFile = fileName.replace("{storageType}",this.storageType).toLowerCase().substr(0,64);
                        sectionData = GlobalFunc.CloneObject(data);
                        delete sectionData.characterInventories[characterName].playerInventory;
                        delete sectionData.characterInventories[characterName].fullGameData;
                        result = this.secureTrade.__SFCodeObj.modStorage.save(sectionFile,toString(sectionData));
                        Logger.get().info("Saving items to " + sectionFile + "! result: " + result);
                        concatResults += ", " + result;
                        fileNames.push(fileName.replace("{storageType}",this.storageType).toLowerCase());
                        if(this._extractConfig.verboseOutput)
                        {
                           sectionFile = fileName.replace("{storageType}","fullgamedata").toLowerCase().substr(0,64);
                           sectionData = GlobalFunc.CloneObject(data);
                           delete sectionData.characterInventories[characterName].playerInventory;
                           delete sectionData.characterInventories[characterName].stashInventory;
                           result = this.secureTrade.__SFCodeObj.modStorage.save(sectionFile,toString(sectionData));
                           Logger.get().info("Saving data to " + sectionFile + "! result: " + result);
                           concatResults += ", " + result;
                        }
                        this.ShowHUDMessage("Saving items to " + (this._extractConfig.verboseOutput ? 3 : 2) + "files! results: " + concatResults,true);
                        return;
                     }
                     fileName = fileName.toLowerCase().substr(0,64);
                     result = this.secureTrade.__SFCodeObj.modStorage.save(fileName,data is String ? data : toString(data));
                     this.ShowHUDMessage("Saving items to " + fileName + "! result: " + result,true);
                     Logger.get().info("Saving items to " + fileName + "! result: " + result);
                     return;
                  }
                  this.ShowHUDMessage("Error: modStorage not available, useCustomFileName is disabled!",true);
                  Logger.get().error("modStorage not available, useCustomFileName is disabled!");
               }
               result = this.secureTrade.__SFCodeObj.call("writeItemsModFile",data is String ? data : toString(data));
               this.ShowHUDMessage("Saving items to itemsmod.ini! result: " + result,true);
               Logger.get().info("Saving items to itemsmod.ini! result: " + result);
            }
            else
            {
               this.ShowHUDMessage("Cannot find SFE, writing to file cancelled!",true);
               Logger.get().error("Cannot find SFE, writing to file cancelled!");
            }
         }
         catch(e:Error)
         {
            ShowHUDMessage("Error saving items! " + e,true);
            Logger.get().error("Error saving items! " + e);
         }
      }
      
      public function ShowHUDMessage(message:String, forceShow:Boolean = false) : void
      {
         if(this._verboseOutput || forceShow)
         {
            GlobalFunc.ShowHUDMessage("[" + this.modName + " v" + this.version + "] " + message);
         }
      }
      
      public function get storageType() : String
      {
         var containerData:Object = GameApiDataExtractor.getApiData("ContainerOptionsData");
         if(containerData.isStash)
         {
            return "stashbox";
         }
         if(containerData.storageMode == 7)
         {
            return "scrapbox";
         }
         if(containerData.storageMode == 8)
         {
            return "ammobox";
         }
         if(containerData.storageMode == 9)
         {
            return "aidbox";
         }
         return "container";
      }
      
      public function isValidMode(mode:uint) : Boolean
      {
         return false;
      }
      
      private function isValidType(item:Object) : Boolean
      {
         var matchingFilterFlags:Array = [];
         var i:int = 0;
         try
         {
            if(!Boolean(_filterTypes) || _filterTypes.length == 0)
            {
               return true;
            }
            while(i < _filterTypes.length)
            {
               matchingFilterFlags = matchingFilterFlags.concat(ItemTypes.ITEM_TYPES[_filterTypes[i]]);
               i++;
            }
            return matchingFilterFlags.some(function(flag:int):Boolean
            {
               return item.filterFlag & flag;
            });
         }
         catch(e:Error)
         {
            Logger.get().errorHandler("Error checking type",e);
         }
         return false;
      }
      
      public function getInvalidModeMessage() : String
      {
         return "Invalid mode";
      }
      
      public function showInvalidModeMessage() : void
      {
         this.ShowHUDMessage(this.getInvalidModeMessage());
      }
      
      private function onInventoryItemCardDataUpdate(event:FromClientDataEvent) : void
      {
         var data:Object = event.data;
         itemCardEntries[data.serverHandleID] = GlobalFunc.CloneObject(data);
      }
   }
}

