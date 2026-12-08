package extractors
{
   import Shared.AS3.Data.BSUIDataManager;
   import Shared.AS3.Events.CustomEvent;
   
   public class GameApiDataExtractor
   {
      
      public static const EVENT_TRANSFER_ITEM:String = "Container::TransferItem";
      
      public static const EVENT_INSPECT_ITEM:String = "Container::InspectItem";
      
      public static const EVENT_ITEM_SELECTED:String = "SecureTrade::OnItemSelected";
      
      public static const EVENT_SCRAP_ITEM:String = "Workbench::ScrapItem";
      
      public static const EVENT_NPC_SELL_ITEM:String = "NPCVend::SellItem";
      
      public static const EVENT_NPC_BUY_ITEM:String = "NPCVend::BuyItem";
      
      public static const EVENT_CAMP_BUY_ITEM:String = "CampVend::BuyItem";
      
      public static const EVENT_CAMP_DISPLAY_ITEM:String = "CampVend::DisplayItem";
      
      public static const EVENT_CAMP_DISPLAY_DECORATE_ITEM_IN_SLOT:String = "CampDecorate::DisplayDecorateItemInSlot";
      
      public static const EVENT_CAMP_SELL_ITEM:String = "CampVend::SellItem";
      
      public static const EVENT_LOCK_ITEM:String = "Container::TransferLockToggle";
      
      public static const EVENT_TAKE_ALL:String = "Container::TakeAll";
      
      public static const EVENT_MENU_EXIT:String = "SecureTrade::ExitMenu";
      
      public static var PlayerInventoryData:String = "PlayerInventoryData";
      
      public static var CharacterInfoData:String = "CharacterInfoData";
      
      public static var AccountInfoData:String = "AccountInfoData";
      
      public static var InventoryItemCardData:String = "InventoryItemCardData";
      
      private static var GAME_API_METHODS:Array = ["AccountInfoData","AccountUpgradesStoreItemData","ActiveEmoteData","AthenaData","AthenaDetailsData","AthenaEditSettingsData","AthenaImagesData","AthenaNavigateData","BabylonAvailableMapsData","BabylonBleedoutUIData","BabylonCenterPrintData","BabylonCombatFeedUIData","BabylonData","BabylonItemUIData","BabylonSpectatorHUDUIData","BabylonUIData","BestBuildFlyoutData","BrahminNameData","BuildDynamicData","BuildStaticData","ButtonBarData","CameraScopeData","CampCustomizersDataProvider","CampSlotsData","CampVendingOfferData","CardPacksUIData","CasinoData","ChallengeCompleteData","ChallengeData","ChallengeTrackerData","ChallengeTrackerUpdateData","CharacterCardData","CharacterInfoData","CharacterListData","CharacterMenuListData","CharacterNameData","CloudData","CompassData","ContainerOptionsData","ControlMapData","ConversationHistoryData","CreditsMenuShuttle","CurrencyData","CustomerSupportData","DailyOpsModalData","DamageNumberUIData","DeathData","DeathReviveData"
      ,"DefaultMenuListData","DeleteCharacterData","DialogueData","EncounterHealthMeterArray","EndOfMatchUIData","ExamineMenuMode","ExpeditionLocationsData","ExpeditionsPostMatchData","ExternalPurchaseItemData","FanfareData","FanfareQuestAcceptData","FireForgetEvent","FishingData","FriendsContextMenuData","FriendsListDataCold","FriendsListDataHot","FrobberData","GameStatePromptData","HelpMenuShuttle","HitIndicators","HotMapMarkerData","HotReconMarkerData","HubMenuShuttle","HUDColors","HUDMessageProvider","HUDModeData","HUDRightMetersData","HUDVOFlyoutData","ImageFixtureManagerData","InventoryItemCardData","InvitePlayerMenuData","ItemLevelEligibilityData","KeypadInfoData","LegendaryPerksMenuData","LobbyMenuList","LoginInfoData","LoginLegalData","LoginResponseData","LoginSpinnerData","MainMenuListData","MapMenuData","MapMenuDataChanges","MapMenuFlyoutData","MenuStackData","MessageEvents","MotdData","MyOffersData","NewPlayerLoadoutsData","NonStaticSeasonData","onLoginOpen","OtherInventoryTypeData"
      ,"PageTabData","PartyMenuList","PerkCardGameModeFilterUIData","PerksUIData","PetGiftFlyoutData","PetLevelUpRewardFlyoutData","PetMarkers","PetProgressionTrackData","PetProgressionUpdateNode","PhotoGalleryData","PhotoInfoDynamicData","pingArray","PipBoyChangesProvider","PipBoyFooterProvider","PipBoyINVFooterProvider","PlayerStatsUIData","PlayMenuListData","PlayMenuOptionsData","PowerArmorInfoData","ProximityTrackersProvider","PublicTeamsData","PurchaseCompleteData","PVPData","PVPScoreEventData","QuestEventData","QuestTrackerData","QuestTrackerProvider","QuickPlayMenuData","RadialMenuActiveEffectListData","RadialMenuExpandedListData","RadialMenuExpandMeterData","RadialMenuListData","RadialMenuStateData","RadialMenuStatus","RecentActivitiesData","RecentActivityNavigateData","RecentPlayersListDataCold","RecentPlayersListDataHot","ReconMarkerData","RegionNamesData","ReputationData","ScoreboardData","ScoreboardFilterData","ScreenResolutionData","SeasonData","SeasonRewardClaimedFlyoutData","SeasonSelectorData"
      ,"SeasonWidgetData","ServerPromptData","ServiceStaticData","SettingsInfoData","SharedPerksUIData","SocialMenuData","SocialMenuNavigateData","SocialNotificationData","SpeakerNamePosData","SpecialBuildsData","SpeechToTextData","SplashData","StaticSeasonData","StoreAtomPackData","StoreBrowserImage","StoreCategoryData","StoreFilters","StoreItemData","StoreMenuData","StorePageData","TargetData","TeamMarkers","TextInputData","TheirOffersData","TutorialModalData","UniversalRewardData","UniversalRewardsItemCard","UpdateRankData","VendingHistoryInfoData","VoiceChatAreaData","WorkshopBlueprintData","WorkshopBudgetData","WorkshopButtonBarData","WorkshopCategoriesData","WorkshopCategoryData","WorkshopConfigData","WorkshopEditModeData","WorkshopItemCard","WorkshopItemCardData","WorkshopItemsData","WorkshopMarkers","WorkshopMessageData","WorkshopStateData","WorkshopStatusData","WorkshopUpdateCategory","WorkshopUpdateItem","WorkshopVariantsData","WorldData"];
      
      public function GameApiDataExtractor()
      {
         super();
      }
      
      public static function getFullApiData(array:Array) : Object
      {
         var gameApiData:Object = {};
         if(array == null || array.length < 1)
         {
            array = GAME_API_METHODS;
         }
         array.forEach(function(api:String):void
         {
            gameApiData[api] = getApiData(api);
         });
         return gameApiData;
      }
      
      public static function getApiData(api:String) : Object
      {
         try
         {
            return BSUIDataManager.GetDataFromClient(api).data;
         }
         catch(e:Error)
         {
         }
         return {"message":"Error extracting data for " + api};
      }
      
      public static function getAccountInfoData() : Object
      {
         return getApiData(AccountInfoData);
      }
      
      public static function getCharacterInfoData() : Object
      {
         return getApiData(CharacterInfoData);
      }
      
      public static function getInventoryItemCardData() : Object
      {
         return getApiData(InventoryItemCardData);
      }
      
      public static function inspectItem(serverHandleID:Number, fromContainer:Boolean) : void
      {
         BSUIDataManager.dispatchEvent(new CustomEvent(EVENT_INSPECT_ITEM,{
            "serverHandleID":serverHandleID,
            "fromContainer":fromContainer
         }));
      }
      
      public static function selectItem(serverHandleID:Number, fromContainer:Boolean) : void
      {
         BSUIDataManager.dispatchEvent(new CustomEvent(EVENT_ITEM_SELECTED,{
            "serverHandleID":serverHandleID,
            "isSelectionValid":true,
            "fromContainer":fromContainer
         }));
      }
      
      public static function subscribeInventoryItemCardData(func:Function) : void
      {
         BSUIDataManager.Subscribe(InventoryItemCardData,func);
      }
      
      public static function transferItem(item:Object, fromContainer:Boolean = false, partialQuantity:int = -1) : void
      {
         var quantity:uint = partialQuantity === -1 ? uint(item.count) : uint(partialQuantity);
         BSUIDataManager.dispatchEvent(new CustomEvent(EVENT_TRANSFER_ITEM,{
            "serverHandleID":item.serverHandleID,
            "quantity":quantity,
            "fromContainer":fromContainer,
            "containerID":item.containerID
         }));
      }
      
      public static function scrapItem(item:Object, partialQuantity:int = -1) : void
      {
         var quantity:int = partialQuantity === -1 ? int(item.count) : partialQuantity;
         BSUIDataManager.dispatchEvent(new CustomEvent(EVENT_SCRAP_ITEM,{
            "serverHandleID":item.serverHandleID,
            "quantity":quantity
         }));
      }
      
      public static function sellItem(item:Object, partialQuantity:int = -1) : void
      {
         var quantity:uint = partialQuantity === -1 ? uint(item.count) : uint(partialQuantity);
         BSUIDataManager.dispatchEvent(new CustomEvent(EVENT_NPC_SELL_ITEM,{
            "serverHandleID":item.serverHandleID,
            "quantity":quantity
         }));
      }
      
      public static function campAssignItem(item:Object, fromContainer:Boolean) : void
      {
         BSUIDataManager.dispatchEvent(new CustomEvent(EVENT_CAMP_DISPLAY_ITEM,{
            "serverHandleID":item.serverHandleID,
            "fromContainer":fromContainer
         }));
      }
      
      public static function displayAssignItem(item:Object, fromContainer:Boolean) : void
      {
         BSUIDataManager.dispatchEvent(new CustomEvent(EVENT_CAMP_DISPLAY_DECORATE_ITEM_IN_SLOT,{
            "serverHandleID":item.serverHandleID,
            "fromContainer":fromContainer
         }));
      }
      
      public static function campSellItem(serverHandleID:uint, quantity:uint, price:uint) : void
      {
         BSUIDataManager.dispatchEvent(new CustomEvent(EVENT_CAMP_SELL_ITEM,{
            "serverHandleID":serverHandleID,
            "quantity":quantity,
            "price":price,
            "partialOffer":true,
            "fromContainer":false
         }));
      }
      
      public static function npcBuyItem(serverHandleID:uint, quantity:int) : void
      {
         BSUIDataManager.dispatchEvent(new CustomEvent(EVENT_NPC_BUY_ITEM,{
            "serverHandleID":serverHandleID,
            "quantity":quantity
         }));
      }
      
      public static function campBuyItem(serverHandleID:uint, count:int, price:int) : void
      {
         BSUIDataManager.dispatchEvent(new CustomEvent(EVENT_CAMP_BUY_ITEM,{
            "serverHandleID":serverHandleID,
            "count":count,
            "price":price
         }));
      }
      
      public static function toggleLockItem(serverHandleID:uint, fromContainer:Boolean, containerID:uint) : void
      {
         BSUIDataManager.dispatchEvent(new CustomEvent(EVENT_LOCK_ITEM,{
            "serverHandleID":serverHandleID,
            "fromContainer":fromContainer,
            "containerID":containerID
         }));
      }
      
      public static function lootAll() : void
      {
         BSUIDataManager.dispatchEvent(new CustomEvent(EVENT_TAKE_ALL,{"containerID":uint(0)}));
      }
      
      public static function exitMenu() : void
      {
         BSUIDataManager.dispatchEvent(new CustomEvent(EVENT_MENU_EXIT,{}));
      }
   }
}

