package
{
   import Shared.GlobalFunc;
   import utils.CampAssignContainer;
   import utils.Logger;
   import utils.Parser;
   
   public class InventOmaticConfig
   {
      
      private static var _config:Object;
      
      public static const DEFAULT_SHOW_BUTTON_STATE:Boolean = true;
      
      private static const _ID:String = "R_ID";
      
      private static const _AMOUNT:String = "R_AMOUNT";
      
      private static const AMOUNT:String = "{amount}";
      
      private static const TITLE_EXTRACT:String = "Extract Items";
      
      private static const TITLE_SCRAP:String = "AutoScrap";
      
      private static const TITLE_TRANSFER:String = "Trans_" + _ID;
      
      private static const TITLE_TRANSFER_SUBCONFIG:String = "Subconfig_" + _ID;
      
      private static const TITLE_LOOT:String = "AutoLoot";
      
      private static const TITLE_NPC_SELL:String = "AutoSell";
      
      private static const TITLE_ASSIGN:String = "Assign " + AMOUNT;
      
      private static const TITLE_BUY:String = "AutoBuy";
      
      private static const ARRAY_DESC:String = "[object Array]";
      
      private static var toggleDebugKeyCode:uint = 192;
      
      private static var extractKeyCode:uint = 79;
      
      private static var transferKeyCode:uint = 80;
      
      private static var lootKeyCode:uint = 70;
      
      private static var scrapKeyCode:uint = 71;
      
      private static var npcSellKeyCode:uint = 78;
      
      private static var buyKeyCode:uint = 66;
      
      private static var campAssignKeyCode:uint = 85;
      
      private static var lockAllKeyCode:uint = 75;
      
      private static var calculateCatWeightKeyCode:uint = 116;
      
      private static var swapToPlayerInventoryHotkey:uint = 0;
      
      private static var swapToContainerInventoryHotkey:uint = 0;
      
      private static var testRunOverrideHotkey:uint = 17;
      
      private static var cancelCloseMenuHotkey:uint = 0;
      
      public function InventOmaticConfig()
      {
         super();
      }
      
      public static function get() : Object
      {
         return _config;
      }
      
      public static function get ToggleDebugKeyCode() : uint
      {
         return toggleDebugKeyCode;
      }
      
      public static function get ExtractKeyCode() : uint
      {
         return extractKeyCode;
      }
      
      public static function get TransferKeyCode() : uint
      {
         return transferKeyCode;
      }
      
      public static function get LootKeyCode() : uint
      {
         return lootKeyCode;
      }
      
      public static function get ScrapKeyCode() : uint
      {
         return scrapKeyCode;
      }
      
      public static function get NpcSellKeyCode() : uint
      {
         return npcSellKeyCode;
      }
      
      public static function get BuyKeyCode() : uint
      {
         return buyKeyCode;
      }
      
      public static function get CampAssignKeyCode() : uint
      {
         return campAssignKeyCode;
      }
      
      public static function get LockAllKeyCode() : uint
      {
         return lockAllKeyCode;
      }
      
      public static function get CalculateCatWeightKeyCode() : uint
      {
         return calculateCatWeightKeyCode;
      }
      
      public static function get SwapToPlayerInventoryHotkey() : uint
      {
         return swapToPlayerInventoryHotkey;
      }
      
      public static function get SwapToContainerInventoryHotkey() : uint
      {
         return swapToContainerInventoryHotkey;
      }
      
      public static function get TestRunOverrideHotkey() : uint
      {
         return testRunOverrideHotkey;
      }
      
      public static function get CancelCloseMenuHotkey() : uint
      {
         return cancelCloseMenuHotkey;
      }
      
      public static function init(jsonObject:*) : Object
      {
         var config:* = jsonObject;
         config.itemNamesGroupConfig = loadItemNamesGroupConfig(config.itemNamesGroupConfig);
         var itemGroups:Object = config.itemNamesGroupConfig;
         if(!config.extractConfig)
         {
            config.extractConfig = loadDefaultExtractConfig(config);
            setName(config.extractConfig,TITLE_EXTRACT);
         }
         else
         {
            config.extractConfig = loadExtractConfig(config.extractConfig);
         }
         if(config.scrapConfig)
         {
            config.scrapConfig = loadScrapConfig(itemGroups,config.scrapConfig);
            setName(config.scrapConfig,TITLE_SCRAP);
            setMaxItems(config.scrapConfig);
         }
         if(config.transferConfig)
         {
            config.transferConfig = loadTransferConfig(itemGroups,config.transferConfig);
         }
         else
         {
            config.transferConfig = [];
         }
         if(config.lootConfig)
         {
            setName(config.lootConfig,TITLE_LOOT);
            setMaxItems(config.lootConfig);
            config.lootConfig = loadLootConfig(itemGroups,config.lootConfig);
         }
         if(config.npcSellConfig)
         {
            config.npcSellConfig = loadNpcSellConfig(itemGroups,config.npcSellConfig);
            setName(config.npcSellConfig,TITLE_NPC_SELL);
            setMaxItems(config.npcSellConfig);
         }
         if(config.campAssignConfig)
         {
            config.campAssignConfig = loadAssignConfig(itemGroups,config.campAssignConfig);
         }
         else
         {
            config.campAssignConfig = {
               "enabled":false,
               "configs":[]
            };
         }
         if(config.buyConfig)
         {
            setName(config.buyConfig,TITLE_BUY);
            setMaxItems(config.buyConfig);
            config.buyConfig.ignoreItemNames = filterIgnoreItemNames(expandItemGroups(itemGroups,config.buyConfig.ignoreItemNames || []));
            for each(var c in config.buyConfig.configs)
            {
               c.itemNames = expandItemGroups(itemGroups,c.itemNames || []);
            }
         }
         if(config.protectionConfig)
         {
            if(config.protectionConfig.saleProtection)
            {
               config.protectionConfig.saleProtection.itemNames = expandItemGroups(itemGroups,config.protectionConfig.saleProtection.itemNames || []);
            }
            if(config.protectionConfig.scrapProtection)
            {
               config.protectionConfig.scrapProtection.itemNames = expandItemGroups(itemGroups,config.protectionConfig.scrapProtection.itemNames || []);
            }
            if(config.protectionConfig.transferProtection)
            {
               config.protectionConfig.transferProtection.itemNames = expandItemGroups(itemGroups,config.protectionConfig.transferProtection.itemNames || []);
            }
            if(config.protectionConfig.transferProtection && config.protectionConfig.transferProtection.disableForContainers)
            {
               for(c in config.protectionConfig.transferProtection.disableForContainers)
               {
                  config.protectionConfig.transferProtection.disableForContainers[c] = config.protectionConfig.transferProtection.disableForContainers[c].toUpperCase();
               }
            }
         }
         if(!config.uiConfig)
         {
            config.uiConfig = {
               "enabled":true,
               "hideHeader":true,
               "hideVignette":true,
               "expandItemLists":{"items":19},
               "categoryBar":{
                  "scaleX":1,
                  "scaleY":1,
                  "x":0,
                  "y":-65,
                  "alphaBG":100
               },
               "playerInventory":{
                  "scaleX":1,
                  "scaleY":1,
                  "x":-132,
                  "y":-177,
                  "alphaBG":25
               },
               "otherInventory":{
                  "scaleX":1,
                  "scaleY":1,
                  "x":132,
                  "y":-177,
                  "alphaBG":25
               },
               "slotInfo":{
                  "scaleX":1,
                  "scaleY":1,
                  "x":-341,
                  "y":-97,
                  "alphaBG":50
               },
               "itemCardContainer":{
                  "scaleX":1,
                  "scaleY":1,
                  "x":0,
                  "y":120,
                  "alphaBG":50
               },
               "itemCard":{"x":0},
               "itemDescription":{
                  "scaleX":1,
                  "scaleY":1,
                  "x":-170,
                  "y":0,
                  "width":300,
                  "textAlign":"center"
               },
               "buttonBar":{
                  "scaleX":0.9,
                  "scaleY":0.9,
                  "x":0,
                  "y":25
               }
            };
         }
         if(!config.localizationConfig)
         {
            config.localizationConfig = {};
         }
         config.categoryWeightConfig = loadCategoryWeightConfig(config.categoryWeightConfig);
         config.additionalColumnsConfig = loadAdditionalColumnsConfig(config.additionalColumnsConfig);
         config.defaultVendorItemPrice = loadDefaultVendorItemPriceConfig(config.defaultVendorItemPrice);
         config.testRunOverride = loadTestRunOverrideConfig(config.testRunOverride);
         initHotkeys(config);
         _config = config;
         return _config;
      }
      
      private static function initHotkeys(config:*) : void
      {
         if(config)
         {
            toggleDebugKeyCode = Parser.parseHotkey(config.toggleDebugHotkey,toggleDebugKeyCode);
            extractKeyCode = Parser.parseHotkey(config.extractConfig,extractKeyCode);
            lootKeyCode = Parser.parseHotkey(config.lootConfig,lootKeyCode);
            npcSellKeyCode = Parser.parseHotkey(config.npcSellConfig,npcSellKeyCode);
            if(config.protectionConfig)
            {
               lockAllKeyCode = Parser.parseHotkey(config.protectionConfig.itemLocking,lockAllKeyCode);
            }
            buyKeyCode = Parser.parseHotkey(config.buyConfig,buyKeyCode);
            calculateCatWeightKeyCode = Parser.parseHotkey(config.categoryWeightConfig,calculateCatWeightKeyCode);
            config.categoryWeightConfig.hotkey = calculateCatWeightKeyCode;
            for(var c in config.scrapConfig.configs)
            {
               config.scrapConfig.configs[c].hotkey = Parser.parseHotkey(config.scrapConfig.configs[c],scrapKeyCode);
            }
            for(c in config.transferConfig)
            {
               config.transferConfig[c].hotkey = Parser.parseHotkey(config.transferConfig[c],transferKeyCode);
            }
            for(c in config.campAssignConfig.configs)
            {
               config.campAssignConfig.configs[c].hotkey = Parser.parseHotkey(config.campAssignConfig.configs[c],campAssignKeyCode);
            }
            swapToPlayerInventoryHotkey = Parser.parseHotkey(config.swapToPlayerInventoryHotkey,0);
            swapToContainerInventoryHotkey = Parser.parseHotkey(config.swapToContainerInventoryHotkey,0);
            testRunOverrideHotkey = Parser.parseHotkey(config.testRunOverride,testRunOverrideHotkey);
            cancelCloseMenuHotkey = Parser.parseHotkey(config.cancelCloseMenuHotkey,0);
         }
      }
      
      private static function setName(config:*, defaultName:String) : void
      {
         if(!config.name)
         {
            config.name = defaultName;
         }
      }
      
      private static function setMaxItems(config:*) : void
      {
         config.maxItems = Parser.parsePositiveNumber(config.maxItems);
      }
      
      private static function expandItemGroups(itemGroups:Object, originalNames:Array) : Array
      {
         var itemNames:Array = [];
         for each(var nameOrNames in originalNames)
         {
            if(nameOrNames is Array)
            {
               var resolvedChoices:Array = [];
               for each(var n in nameOrNames)
               {
                  resolvedChoices = resolvedChoices.concat(itemGroups[n] != null ? itemGroups[n] : [n]);
               }
               itemNames.push(resolvedChoices);
            }
            else
            {
               itemNames = itemNames.concat(itemGroups[nameOrNames] != null ? itemGroups[nameOrNames] : [nameOrNames]);
            }
         }
         return itemNames;
      }
      
      private static function loadDefaultExtractConfig(config:*) : *
      {
         var cnf:* = {};
         cnf.enabled = true;
         cnf.name = TITLE_EXTRACT;
         cnf.additionalItemDataForAll = config.additionalItemDataForAll;
         cnf.showButton = config.showExtractButton;
         cnf.hotkey = config.extractHotkey;
         cnf.verboseOutput = config.verboseOutput;
         cnf.apiMethods = config.apiMethods;
         cnf.useCustomFormat = false;
         cnf.customFormat = {};
         return cnf;
      }
      
      private static function loadExtractConfig(config:*) : *
      {
         var cnf:* = config;
         cnf.name = config.name != null ? config.name : TITLE_EXTRACT;
         if(cnf.enabled && cnf.useCustomFormat)
         {
            if(cnf.customFormat == null)
            {
               cnf.customFormat = {};
               cnf.customFormat.format = "json";
            }
            else
            {
               cnf.customFormat.format = cnf.customFormat.format.toLowerCase();
               cnf.customFormat.delimiter = cnf.customFormat.delimiter != null ? cnf.customFormat.delimiter : ";";
               cnf.customFormat.delimiterLine = cnf.customFormat.delimiterLine != null ? cnf.customFormat.delimiterLine : "\n";
               cnf.customFormat.valueNotFound = cnf.customFormat.valueNotFound != null ? cnf.customFormat.valueNotFound : "";
               cnf.customFormat.displayColumnNames = cnf.customFormat.displayColumnNames != null ? cnf.customFormat.displayColumnNames : true;
               cnf.customFormat.columns = cnf.customFormat.columns != null && cnf.customFormat.columns.length > 0 ? cnf.customFormat.columns : ["text","count","itemType","itemLevel","numLegendaryStars","legendary_1","legendary_2","legendary_3","legendary_4","isTradable","weight","weightInStash","physical","energy","radiation","poison","fire","cryo","source","char","account"];
            }
         }
         return cnf;
      }
      
      private static function loadTransferConfig(itemGroups:Object, config:*) : *
      {
         if(!(config is Array))
         {
            config = [].concat(config);
         }
         var expandedConfigs:Array = [];
         for(var i in config)
         {
            var c:Object = config[i];
            setName(c,TITLE_TRANSFER);
            c.name = c.name.replace(_ID,i);
            setMaxItems(c);
            if(c.subconfigs != null && c.itemNames != null)
            {
               Logger.get().error("Transfer config " + c.name + ": Only one of itemNames or subconfigs allowed.");
            }
            else if(c.subconfigs == null && c.itemNames != null)
            {
               c.ignoreItemNames = filterIgnoreItemNames(expandItemGroups(itemGroups,c.ignoreItemNames || []));
               c.itemNames = expandItemGroups(itemGroups,c.itemNames);
               c.wasSubconfig = false;
               expandedConfigs.push(c);
            }
            else if(c.subconfigs != null && c.itemNames == null)
            {
               var first:Boolean = false;
               var j:int = 0;
               for each(var s in c.subconfigs)
               {
                  var expanded:Object = GlobalFunc.CloneObject(c);
                  if(!first)
                  {
                     first = true;
                     expanded.showButton = c.showButton;
                  }
                  else
                  {
                     expanded.showButton = false;
                     setName(s,TITLE_TRANSFER_SUBCONFIG);
                     expanded.name = c.name + "_" + s.name.replace(_ID,j);
                  }
                  expanded.enabled = s.enabled != null ? s.enabled : c.enabled;
                  expanded.debug = s.debug != null ? s.debug : c.debug;
                  expanded.testRun = s.testRun != null ? s.testRun : c.testRun;
                  expanded.transferEquipped = s.transferEquipped != null ? s.transferEquipped : c.transferEquipped;
                  expanded.transferFavorite = s.transferFavorite != null ? s.transferFavorite : c.transferFavorite;
                  expanded.transferAssigned = s.transferAssigned != null ? s.transferAssigned : c.transferAssigned;
                  expanded.transferLocked = s.transferLocked != null ? s.transferLocked : c.transferLocked;
                  expanded.transferLegendaries = s.transferLegendaries != null ? s.transferLegendaries : c.transferLegendaries;
                  expanded.onlyKnownPlans = s.onlyKnownPlans != null ? s.onlyKnownPlans : c.onlyKnownPlans;
                  expanded.onlyUnknownPlans = s.onlyUnknownPlans != null ? s.onlyUnknownPlans : c.onlyUnknownPlans;
                  expanded.delay = s.delay != null ? s.delay : c.delay;
                  expanded.amount = s.amount;
                  expanded.exactAmountInDestination = s.exactAmountInDestination;
                  expanded.types = s.types;
                  expanded.weaponTypes = s.weaponTypes;
                  expanded.matchMode = s.matchMode;
                  expanded.checkAccountName = s.checkAccountName != null ? s.checkAccountName : c.checkAccountName;
                  expanded.accountName = s.accountName != null ? s.accountName : c.accountName;
                  expanded.checkCharacterName = s.checkCharacterName != null ? s.checkCharacterName : c.checkCharacterName;
                  expanded.characterName = s.characterName != null ? s.characterName : c.characterName;
                  expanded.checkContainerName = s.checkContainerName != null ? s.checkContainerName : c.checkContainerName;
                  expanded.containerName = s.containerName != null ? s.containerName : c.containerName;
                  expanded.itemNames = expandItemGroups(itemGroups,s.itemNames || []);
                  expanded.ignoreItemNames = filterIgnoreItemNames(expandItemGroups(itemGroups,s.ignoreItemNames || []));
                  expanded.direction = s.direction;
                  expanded.wasSubconfig = true;
                  expandedConfigs.push(expanded);
                  j += 1;
               }
            }
         }
         for each(c in expandedConfigs)
         {
            c.transferLegendaries = prepTransferLegendaries(c);
            c.itemNames = expandItemAlternatives(c);
         }
         return expandedConfigs;
      }
      
      private static function prepTransferLegendaries(config:Object) : Array
      {
         if(!config)
         {
            return [];
         }
         if(config.transferLegendaries is Array)
         {
            return config.transferLegendaries;
         }
         if(config.transferLegendaries is Number)
         {
            var transferLegendaries:Array = [];
            var i:int = 1;
            while(i <= config.transferLegendaries)
            {
               transferLegendaries.push(i);
               i++;
            }
            return transferLegendaries;
         }
         if(Boolean(config.transferLegendaries))
         {
            return [1,2,3,4,5];
         }
         return [];
      }
      
      public static function expandItemAlternatives(config:Object) : Array
      {
         var i:int = 0;
         var itemNames:Array = new Array(config.itemNames.length);
         while(i < config.itemNames.length)
         {
            itemNames[i] = new Array();
            if(config.itemNames[i] is Array)
            {
               for each(var item in config.itemNames[i])
               {
                  itemNames[i].push(item);
               }
            }
            else if(config.itemNames[i] is String)
            {
               itemNames[i].push(config.itemNames[i]);
            }
            if(config.altItemNames && config.altItemNames.length > i)
            {
               if(config.altItemNames[i] is Array)
               {
                  for each(item in config.altItemNames[i])
                  {
                     itemNames[i].push(item);
                  }
               }
               else if(config.altItemNames[i] is String)
               {
                  itemNames[i].push(config.altItemNames[i]);
               }
            }
            i++;
         }
         return itemNames;
      }
      
      private static function loadAssignConfig(itemGroups:Object, config:*) : *
      {
         if(!config.configs || !(config.configs is Array))
         {
            config.onlyHighlightedItem = true;
            config.configs = [].concat(config);
         }
         for(c in config.configs)
         {
            if(!config.configs[c].assignMode)
            {
               config.configs[c].assignMode = CampAssignContainer.OTHER;
            }
            setName(config.configs[c],TITLE_ASSIGN);
            config.configs[c].name = config.configs[c].name.replace(_AMOUNT,AMOUNT).replace(AMOUNT,config.configs[c].amount);
            if(config.configs[c].configs != null)
            {
               for each(var subconfig in config.configs[c].configs)
               {
                  subconfig.itemNames = expandItemGroups(itemGroups,subconfig.itemNames || []);
               }
            }
         }
         return config;
      }
      
      private static function loadNpcSellConfig(itemGroups:Object, config:*) : *
      {
         if(!config.configs)
         {
            config.configs = new Array(config);
         }
         else if(config.configs.length == 0)
         {
            config.enabled = false;
         }
         config.ignoreItemNames = filterIgnoreItemNames(expandItemGroups(itemGroups,config.ignoreItemNames || []));
         for each(var c in config.configs)
         {
            c.itemNames = expandItemGroups(itemGroups,c.itemNames || []);
         }
         return config;
      }
      
      private static function loadScrapConfig(itemGroups:Object, config:*) : *
      {
         if(!config)
         {
            config = {"enabled":false};
         }
         if(!config.configs)
         {
            config.configs = [].concat(config);
         }
         else if(config.configs.length == 0)
         {
            config.enabled = false;
         }
         if(!config.ignoreItemNames)
         {
            config.ignoreItemNames = [];
         }
         config.ignoreItemNames = filterIgnoreItemNames(expandItemGroups(itemGroups,config.ignoreItemNames));
         for each(var c in config.configs)
         {
            setName(c,TITLE_SCRAP);
            setMaxItems(c);
            c.hotkey = c.hotkey != null ? c.hotkey : config.hotkey;
            c.name = c.name != null ? c.name : config.name;
            c.debug = c.debug != null ? c.debug : config.debug;
            c.testRun = Parser.parseBoolean(c.testRun != null ? c.testRun : config.testRun,true);
            c.showButton = c.showButton != null ? c.showButton : config.showButton;
            c.showMessage = c.showMessage != null ? c.showMessage : config.showMessage;
            c.repeat = c.repeat != null ? c.repeat : config.repeat;
            c.delay = c.delay != null ? c.delay : config.delay;
            c.excluded = expandItemGroups(itemGroups,c.excluded || []);
            c.ignoreItemNames = c.ignoreItemNames != null ? filterIgnoreItemNames(expandItemGroups(itemGroups,c.ignoreItemNames)).concat(config.ignoreItemNames) : config.ignoreItemNames;
         }
         return config;
      }
      
      private static function loadLootConfig(itemGroups:Object, config:*) : *
      {
         if(!config.configs)
         {
            config.configs = [];
         }
         if(config.matchMode == MatchMode.ALL)
         {
            config.itemNames = [[MatchMode.ALL]];
         }
         else
         {
            config.itemNames = expandItemGroups(itemGroups,config.itemNames || []);
         }
         config.ignoreItemNames = filterIgnoreItemNames(expandItemGroups(itemGroups,config.ignoreItemNames || []));
         config.transferLegendaries = prepTransferLegendaries(config);
         for each(var c in config.configs)
         {
            c.itemNames = expandItemGroups(itemGroups,c.itemNames || []);
         }
         return config;
      }
      
      private static function loadCategoryWeightConfig(config:*) : *
      {
         if(config)
         {
            if(config.enabled)
            {
               config.weightLabelWidth = Parser.parsePositiveNumber(config.weightLabelWidth,200);
               config.itemCardDelay = Parser.parsePositiveNumber(config.itemCardDelay,100);
            }
            return config;
         }
         var cnf:* = {};
         cnf.enabled = false;
         return cnf;
      }
      
      private static function loadItemNamesGroupConfig(config:*) : *
      {
         if(!config)
         {
            return {};
         }
         return config;
      }
      
      private static function loadAdditionalColumnsConfig(config:*) : *
      {
         if(!config)
         {
            return {"enabled":false};
         }
         config.enabled = Boolean(config.enabled);
         if(!config.columns)
         {
            config.columns = {};
         }
         config.offsetInventories = Parser.parseNumber(config.offsetInventories,125);
         return config;
      }
      
      private static function loadDefaultVendorItemPriceConfig(config:*) : *
      {
         if(config == null)
         {
            return {"enabled":false};
         }
         if(config is Number || config is String)
         {
            return {
               "enabled":true,
               "defaultValue":config,
               "itemNames":{},
               "categoryNames":{}
            };
         }
         if(!(config is Object))
         {
            return {"enabled":false};
         }
         if(config.defaultValue == null)
         {
            config.defaultValue = -1;
         }
         if(config.itemNames == null)
         {
            config.itemNames = {};
         }
         if(config.categoryNames == null)
         {
            config.categoryNames = {};
         }
         return config;
      }
      
      private static function loadTestRunOverrideConfig(config:*) : *
      {
         if(config == null)
         {
            config = {};
         }
         config.enabled = Parser.parseBoolean(config.enabled,false);
         config.overrideMode = config.overrideMode != null ? config.overrideMode.toUpperCase() : TestrunOverrideMode.FORCE_ON;
         config.hotkey = config.hotkey != null ? config.hotkey : "CTRL";
         config.showText = Parser.parseBoolean(config.showText,true);
         config.x = Parser.parseNumber(config.x,0);
         config.y = Parser.parseNumber(config.y,0);
         config.textSize = Parser.parsePositiveNumber(config.textSize,18);
         config.textFont = config.textFont != null ? config.textFont : "$MAIN_Font_Bold";
         config.textAlign = config.textAlign != null ? config.textAlign.toLowerCase() : "left";
         config.textDisabled = config.textDisabled != null ? config.textDisabled : "Hold {hotkey}) TestRun";
         config.textEnabled = config.textEnabled != null ? config.textEnabled : "TestRun Override ON";
         config.colorDisabled = Parser.parsePositiveNumber(config.colorDisabled,GlobalFunc.COLOR_TEXT_BODY);
         config.colorEnabled = Parser.parsePositiveNumber(config.colorEnabled,GlobalFunc.COLOR_TEXT_HEADER);
         return config;
      }
      
      private static function filterIgnoreItemNames(itemNames:Array) : Array
      {
         return itemNames.filter(function(name:*):Boolean
         {
            return name is String && Boolean(name.length);
         }).map(function(name:*):String
         {
            return name.toLowerCase();
         });
      }
   }
}

