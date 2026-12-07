Scriptname V13SideQuestGlowScript extends Quest

bool bItemDelivered = False
bool bRewardGranted = False
bool bHoloRecovered = False
bool bHoloSeeded = False
bool bAllenCorpsePrepared = False
bool bAllenArmorEquipped = False
bool bDeconLockerStocked = False
bool bWestTekPowerRestored = False
bool bFEVLogsDownloaded = False
bool bZAXChessWon = False
bool bZAXVaultUnlocked = False
bool bRadWarningShown = False
bool bStg20Notified = False
bool bStg22Notified = False
bool bStg25Notified = False
bool bStg30Notified = False
bool bMenuJumpBusy = False
int sceneWaitTicks = 0
int zaxWaitTicks = 0
bool bLostHillsGuardsResetV2 = False
bool bLostHillsGuardsHavokRebuiltV3 = False
bool bStuckRadPurgedV1 = False
bool bWestTekSentryRelocatedV2 = False
bool bWestTekSentryHavokRebuiltV3 = False
bool bZAXSpeakerMovedV2 = False
bool bZAXConversed = False
bool bLostHillsOutfitsRefreshedV4 = False
int zaxPendingAction = 0
bool bZAXUplinkAuthorized = False
bool bZAXHoloGranted = False
bool bPendingLowPowerMsg = False
bool bPendingVoiceStart = False
bool bPendingChessMatch = False
int pendingOverrideMsg = 0
bool bVaultMigratedV11 = False
ObjectReference pSpawnedAuxGenTerm = None
bool bAuxGenPropsRelocatedV2 = False
bool bZAXSceneObservedPlaying = False

bool Function IsWestTekPowerRestored()
    return bWestTekPowerRestored
EndFunction

bool Function AreFEVLogsDownloaded()
    return bFEVLogsDownloaded
EndFunction

bool Function IsZAXUplinkAuthorized()
    return bZAXUplinkAuthorized
EndFunction

bool Function IsZAXConversed()
    return bZAXConversed
EndFunction

bool Function IsZAXVaultUnlocked()
    return bZAXVaultUnlocked
EndFunction

Function RegisterWestTekTerminalListeners()
    Terminal genTerm = Game.GetFormFromFile(0x00001535, "Vault13Chronicles.esp") as Terminal
    if genTerm != None
        RegisterForRemoteEvent(genTerm, "OnMenuItemRun")
    endif
    Terminal viroTerm = Game.GetFormFromFile(0x00001536, "Vault13Chronicles.esp") as Terminal
    if viroTerm != None
        RegisterForRemoteEvent(viroTerm, "OnMenuItemRun")
    endif
    Terminal zaxTerm = Game.GetFormFromFile(0x00001537, "Vault13Chronicles.esp") as Terminal
    if zaxTerm != None
        RegisterForRemoteEvent(zaxTerm, "OnMenuItemRun")
    endif
    Scene zaxSceneReg = Game.GetFormFromFile(0x00013101, "Vault13Chronicles.esp") as Scene
    if zaxSceneReg != None
        RegisterForRemoteEvent(zaxSceneReg, "OnEnd")
    endif
EndFunction

ObjectReference Function GetActiveAuxGenTerminal()
    ObjectReference newTerm = Game.GetFormFromFile(0x0000283A, "Vault13Chronicles.esp") as ObjectReference
    if newTerm != None
        return newTerm
    endif
    if pSpawnedAuxGenTerm != None && !pSpawnedAuxGenTerm.IsDeleted()
        return pSpawnedAuxGenTerm
    endif
    return Game.GetFormFromFile(0x00002830, "Vault13Chronicles.esp") as ObjectReference
EndFunction

ObjectReference Function GetActiveZAXVaultSafe()
    ObjectReference newSafe = Game.GetFormFromFile(0x0000283B, "Vault13Chronicles.esp") as ObjectReference
    if newSafe != None
        return newSafe
    endif
    return Game.GetFormFromFile(0x00002835, "Vault13Chronicles.esp") as ObjectReference
EndFunction

Function NotifyWestTekZAXQuest(bool abForceActivate = False)
    Quest wtzQ = Game.GetFormFromFile(0x0001F000, "Vault13Chronicles.esp") as Quest
    if wtzQ != None && !wtzQ.IsRunning() && !wtzQ.IsCompleted()
        wtzQ.Start()
    endif
    V13SideQuestWestTekZAXScript wtzS = wtzQ as V13SideQuestWestTekZAXScript
    if wtzS != None
        wtzS.SyncFromGlowState(abForceActivate)
    endif
EndFunction

Function RefreshLostHillsGuardOutfits(Actor akCabbot, Actor akTalus)
    if bLostHillsOutfitsRefreshedV4
        return
    endif
    if akCabbot == None || akTalus == None || !akCabbot.Is3DLoaded() || !akTalus.Is3DLoaded()
        return
    endif
    bLostHillsOutfitsRefreshedV4 = True
    Outfit cabbotOut = Game.GetFormFromFile(0x001323A9, "Fallout4.esm") as Outfit
    Armor cabbotCoat = Game.GetFormFromFile(0x000E370E, "Fallout4.esm") as Armor
    if cabbotOut != None
        akCabbot.SetOutfit(cabbotOut, False)
    endif
    if cabbotCoat != None && !akCabbot.IsEquipped(cabbotCoat)
        akCabbot.EquipItem(cabbotCoat, False, True)
    endif
    Outfit talusOut = Game.GetFormFromFile(0x00001045, "Vault13Chronicles.esp") as Outfit
    Armor officerUnder = Game.GetFormFromFile(0x00134294, "Fallout4.esm") as Armor
    Armor caTorso = Game.GetFormFromFile(0x0011D3C3, "Fallout4.esm") as Armor
    Armor caLegR = Game.GetFormFromFile(0x0011D3C4, "Fallout4.esm") as Armor
    Armor caLegL = Game.GetFormFromFile(0x0011D3C5, "Fallout4.esm") as Armor
    Armor caArmR = Game.GetFormFromFile(0x0011D3C6, "Fallout4.esm") as Armor
    Armor caArmL = Game.GetFormFromFile(0x0011D3C7, "Fallout4.esm") as Armor
    if talusOut != None
        akTalus.SetOutfit(talusOut, False)
    endif
    if officerUnder != None && !akTalus.IsEquipped(officerUnder)
        akTalus.EquipItem(officerUnder, False, True)
    endif
    if caTorso != None && !akTalus.IsEquipped(caTorso)
        akTalus.EquipItem(caTorso, False, True)
    endif
    if caLegR != None && !akTalus.IsEquipped(caLegR)
        akTalus.EquipItem(caLegR, False, True)
    endif
    if caLegL != None && !akTalus.IsEquipped(caLegL)
        akTalus.EquipItem(caLegL, False, True)
    endif
    if caArmR != None && !akTalus.IsEquipped(caArmR)
        akTalus.EquipItem(caArmR, False, True)
    endif
    if caArmL != None && !akTalus.IsEquipped(caArmL)
        akTalus.EquipItem(caArmL, False, True)
    endif
EndFunction

Function ForceQuestAlias(int aiAliasID, int aiFormID)
    ObjectReference targetRef = Game.GetFormFromFile(aiFormID, "Vault13Chronicles.esp") as ObjectReference
    ReferenceAlias al = Self.GetAlias(aiAliasID) as ReferenceAlias
    if al != None && targetRef != None
        if al.GetReference() != targetRef
            al.ForceRefTo(targetRef)
        endif
    endif
EndFunction

Function ForceAllGlowAliases()
    ForceQuestAlias(11, 0x00002815) ; Supercomputer ZAX 1.2 (kept bound even after Glow admission)
    if Self.IsCompleted() || Self.GetStage() >= 40 || Self.IsStageDone(40) || bRewardGranted
        return
    endif
    Actor player = Game.GetPlayer()
    Cell westTekCell = Game.GetFormFromFile(0x00002800, "Vault13Chronicles.esp") as Cell
    bool inWestTek = (player != None && westTekCell != None && player.GetParentCell() == westTekCell)

    ForceQuestAlias(0, 0x000035D0)
    if inWestTek
        ForceQuestAlias(1, 0x00002810) ; Fallen Sgt. Dennis Allen inside West Tek
    else
        ObjectReference craterHatch = Game.GetFormFromFile(0x00003601, "Vault13Chronicles.esp") as ObjectReference
        if craterHatch != None
            ForceQuestAlias(1, 0x00003601)
        else
            ForceQuestAlias(1, 0x000035D2)
        endif
    endif
    ForceQuestAlias(2, 0x00003005)
    ForceQuestAlias(3, 0x00002003)
    ForceQuestAlias(4, 0x00003601)
    ForceQuestAlias(5, 0x00002101)
    ForceQuestAlias(6, 0x00003501)
    ForceQuestAlias(7, 0x00002801)
    ForceQuestAlias(8, 0x00002035)
    ForceQuestAlias(9, 0x000035D1)
    ForceQuestAlias(10, 0x000035D0)
    ForceQuestAlias(11, 0x00002815) ; Supercomputer ZAX 1.2
    ForceQuestAlias(12, 0x00002810) ; Fallen Sgt. Dennis Allen
EndFunction

Function PrepareWestTekFacilityState()
    ObjectReference allenObj = Game.GetFormFromFile(0x00002810, "Vault13Chronicles.esp") as ObjectReference
    if allenObj != None
        RegisterForRemoteEvent(allenObj, "OnActivate")
        RegisterForRemoteEvent(allenObj, "OnItemRemoved")
    endif
    ObjectReference zaxPreRef = Game.GetFormFromFile(0x00002815, "Vault13Chronicles.esp") as ObjectReference
    if zaxPreRef != None
        RegisterForRemoteEvent(zaxPreRef, "OnActivate")
    endif
    Actor pPre = Game.GetPlayer()
    Cell westTekCellPre = Game.GetFormFromFile(0x00002800, "Vault13Chronicles.esp") as Cell
    WorldSpace caliWorldPre = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    bool inWestTekPre = (pPre != None && westTekCellPre != None && pPre.GetParentCell() == westTekCellPre)
    bool inCaliPre = (pPre != None && caliWorldPre != None && pPre.GetWorldSpace() == caliWorldPre)
    if !inWestTekPre && !inCaliPre
        return
    endif
    ObjectReference craterHatch = Game.GetFormFromFile(0x00003601, "Vault13Chronicles.esp") as ObjectReference
    if craterHatch != None
        if craterHatch.IsDisabled()
            craterHatch.EnableNoWait()
        endif
        if craterHatch.IsLocked()
            craterHatch.Lock(False, False)
        endif
    endif
    ObjectReference exitDoor = Game.GetFormFromFile(0x00002801, "Vault13Chronicles.esp") as ObjectReference
    if exitDoor != None
        if exitDoor.IsDisabled()
            exitDoor.EnableNoWait()
        endif
        if exitDoor.IsLocked()
            exitDoor.Lock(False, False)
        endif
    endif

    ; Stock Decontamination Locker (0x00002834) once with Hazmat Suit, Rad-X, RadAway, and Mentats
    ObjectReference deconLocker = Game.GetFormFromFile(0x00002834, "Vault13Chronicles.esp") as ObjectReference
    if deconLocker != None && !bDeconLockerStocked
        if deconLocker.IsDisabled()
            deconLocker.EnableNoWait()
        endif
        Form hazmat = Game.GetFormFromFile(0x000CEAC4, "Fallout4.esm")
        Form radx = Game.GetFormFromFile(0x00024057, "Fallout4.esm")
        Form radaway = Game.GetFormFromFile(0x00023742, "Fallout4.esm")
        Form mentats = Game.GetFormFromFile(0x0003377B, "Fallout4.esm")
        if hazmat != None && deconLocker.GetItemCount(hazmat) == 0
            deconLocker.AddItem(hazmat, 1, True)
        endif
        if radx != None && deconLocker.GetItemCount(radx) == 0
            deconLocker.AddItem(radx, 4, True)
        endif
        if radaway != None && deconLocker.GetItemCount(radaway) == 0
            deconLocker.AddItem(radaway, 4, True)
        endif
        if mentats != None && deconLocker.GetItemCount(mentats) == 0
            deconLocker.AddItem(mentats, 2, True)
        endif
        bDeconLockerStocked = True
    endif

    ; Fallen Brotherhood Sergeant Dennis Allen (0x00002810)
    Actor allenCorpse = Game.GetFormFromFile(0x00002810, "Vault13Chronicles.esp") as Actor
    Form holoBase = Game.GetFormFromFile(0x00001454, "Vault13Chronicles.esp")
    Form keycardBase = Game.GetFormFromFile(0x00001512, "Vault13Chronicles.esp")
    Actor player = Game.GetPlayer()
    if allenCorpse != None
        if allenCorpse.IsDisabled()
            allenCorpse.EnableNoWait()
        endif
        if !bAllenArmorEquipped && allenCorpse.Is3DLoaded() && !allenCorpse.IsDead()
            Outfit bosOutfit = Game.GetFormFromFile(0x000E04A0, "Fallout4.esm") as Outfit
            Form bosUniform = Game.GetFormFromFile(0x000DEDEB, "Fallout4.esm")
            if bosOutfit != None
                allenCorpse.SetOutfit(bosOutfit, False)
            endif
            if bosUniform != None
                if allenCorpse.GetItemCount(bosUniform) == 0
                    allenCorpse.AddItem(bosUniform, 1, True)
                endif
                if !allenCorpse.IsEquipped(bosUniform)
                    allenCorpse.EquipItem(bosUniform, False, True)
                endif
                if allenCorpse.IsEquipped(bosUniform)
                    bAllenArmorEquipped = True
                endif
            endif
        elseif !bAllenArmorEquipped && allenCorpse.IsDead()
            bAllenArmorEquipped = True
        endif
        if allenCorpse.Is3DLoaded() && !allenCorpse.IsDead()
            allenCorpse.KillSilent()
        endif
        RegisterForRemoteEvent(allenCorpse as ObjectReference, "OnActivate")
        RegisterForRemoteEvent(allenCorpse as ObjectReference, "OnItemRemoved")
        if !bAllenCorpsePrepared
            if keycardBase != None && allenCorpse.GetItemCount(keycardBase) == 0
                allenCorpse.AddItem(keycardBase, 1, True)
            endif
            if !bHoloRecovered && !bItemDelivered && Self.GetStage() < 25 && holoBase != None
                if (player == None || player.GetItemCount(holoBase) == 0) && allenCorpse.GetItemCount(holoBase) == 0
                    allenCorpse.AddItem(holoBase, 1, True)
                endif
            endif
            bAllenCorpsePrepared = True
        endif
    endif

    ; Disable any leftover vanilla door CollisionMarkers (0x00000021) in existing saves
    Form collMkrBase = Game.GetFormFromFile(0x00000021, "Fallout4.esm")
    if collMkrBase != None
        ObjectReference cm1 = Game.FindClosestReferenceOfType(collMkrBase, 3205.0, 4096.0, 267.0, 32.0)
        if cm1 != None && !cm1.IsDisabled()
            cm1.DisableNoWait(False)
        endif
        ObjectReference cm2 = Game.FindClosestReferenceOfType(collMkrBase, 2561.0, 4353.0, 260.0, 32.0)
        if cm2 != None && !cm2.IsDisabled()
            cm2.DisableNoWait(False)
        endif
        ObjectReference cm3 = Game.FindClosestReferenceOfType(collMkrBase, 2687.0, 6912.0, 268.0, 32.0)
        if cm3 != None && !cm3.IsDisabled()
            cm3.DisableNoWait(False)
        endif
    endif

    ; Sync Auxiliary Generator state (0x00002820..2824) and Console (0x0000283A / fallback spawn)
    ObjectReference genBroken = Game.GetFormFromFile(0x00002820, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference genSparks = Game.GetFormFromFile(0x00002822, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference genRunning = Game.GetFormFromFile(0x00002823, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference genLight = Game.GetFormFromFile(0x00002824, "Vault13Chronicles.esp") as ObjectReference
    if !bAuxGenPropsRelocatedV2
        if genBroken != None && (Math.Abs(genBroken.GetPositionX() - 3345.0) > 5.0 || Math.Abs(genBroken.GetPositionY() - 4325.0) > 5.0 || Math.Abs(genBroken.GetPositionZ() - 256.0) > 5.0)
            genBroken.DisableNoWait(False)
            genBroken.SetScale(0.50)
            genBroken.SetPosition(3345.0, 4325.0, 256.0)
            genBroken.SetAngle(0.0, 0.0, 0.0)
        endif
        if genSparks != None && (Math.Abs(genSparks.GetPositionX() - 3295.0) > 5.0 || Math.Abs(genSparks.GetPositionY() - 4345.0) > 5.0)
            genSparks.DisableNoWait(False)
            genSparks.SetPosition(3295.0, 4345.0, 330.0)
            genSparks.SetAngle(0.0, 0.0, 0.0)
        endif
        if genRunning != None && (Math.Abs(genRunning.GetPositionX() - 3345.0) > 5.0 || Math.Abs(genRunning.GetPositionY() - 4325.0) > 5.0 || Math.Abs(genRunning.GetPositionZ() - 256.0) > 5.0)
            genRunning.DisableNoWait(False)
            genRunning.SetScale(0.50)
            genRunning.SetPosition(3345.0, 4325.0, 256.0)
            genRunning.SetAngle(0.0, 0.0, 0.0)
        endif
        if genLight != None && (Math.Abs(genLight.GetPositionX() - 3265.0) > 5.0 || Math.Abs(genLight.GetPositionY() - 4355.0) > 5.0)
            genLight.DisableNoWait(False)
            genLight.SetPosition(3265.0, 4355.0, 365.0)
            genLight.SetAngle(0.0, 0.0, 0.0)
        endif
        bAuxGenPropsRelocatedV2 = True
    endif
    ObjectReference oldAuxGenTerm = Game.GetFormFromFile(0x00002830, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference auxGenTermNew = Game.GetFormFromFile(0x0000283A, "Vault13Chronicles.esp") as ObjectReference
    if auxGenTermNew != None
        if oldAuxGenTerm != None && !oldAuxGenTerm.IsDisabled()
            oldAuxGenTerm.DisableNoWait(False)
        endif
        if auxGenTermNew.IsDisabled()
            auxGenTermNew.EnableNoWait(False)
        endif
        RegisterForRemoteEvent(auxGenTermNew, "OnActivate")
    else
        if oldAuxGenTerm != None && !oldAuxGenTerm.IsDisabled()
            oldAuxGenTerm.DisableNoWait(False)
        endif
        if inWestTekPre && (pSpawnedAuxGenTerm == None || pSpawnedAuxGenTerm.IsDeleted())
            Form xMkrBase = Game.GetFormFromFile(0x0000003B, "Fallout4.esm")
            Terminal genTermBase = Game.GetFormFromFile(0x00001535, "Vault13Chronicles.esp") as Terminal
            ObjectReference cellAnchor = Game.GetFormFromFile(0x00002832, "Vault13Chronicles.esp") as ObjectReference
            if cellAnchor != None && xMkrBase != None && genTermBase != None
                ObjectReference tmpMkr = cellAnchor.PlaceAtMe(xMkrBase, 1, False, True)
                if tmpMkr != None
                    tmpMkr.SetPosition(3153.23, 4380.32, 256.0)
                    tmpMkr.SetAngle(0.0, 0.0, 90.0)
                    tmpMkr.EnableNoWait(False)
                    pSpawnedAuxGenTerm = tmpMkr.PlaceAtMe(genTermBase as Form, 1, True, False, False)
                    tmpMkr.DisableNoWait(False)
                    tmpMkr.Delete()
                endif
            endif
        endif
        if pSpawnedAuxGenTerm != None
            if pSpawnedAuxGenTerm.IsDisabled()
                pSpawnedAuxGenTerm.EnableNoWait(False)
            endif
            RegisterForRemoteEvent(pSpawnedAuxGenTerm, "OnActivate")
        endif
    endif
    if bWestTekPowerRestored
        if genBroken != None && !genBroken.IsDisabled()
            genBroken.DisableNoWait()
        endif
        if genSparks != None && !genSparks.IsDisabled()
            genSparks.DisableNoWait()
        endif
        if genRunning != None && genRunning.IsDisabled()
            genRunning.EnableNoWait()
        endif
        if genLight != None && genLight.IsDisabled()
            genLight.EnableNoWait()
        endif
    else
        if genBroken != None
            if genBroken.GetPositionX() < 2800.0
                if !genBroken.IsDisabled()
                    genBroken.DisableNoWait(False)
                endif
            elseif genBroken.IsDisabled()
                genBroken.EnableNoWait()
            endif
        endif
        if genSparks != None && genSparks.IsDisabled()
            genSparks.EnableNoWait()
        endif
        if genRunning != None && !genRunning.IsDisabled()
            genRunning.DisableNoWait()
        endif
        if genLight != None && !genLight.IsDisabled()
            genLight.DisableNoWait()
        endif
    endif

    ; Sync ZAX 1.2 Mainframe Speaker (0x00002815) & High-Security Vault (0x00002835)
    ObjectReference zaxSpeaker = Game.GetFormFromFile(0x00002815, "Vault13Chronicles.esp") as ObjectReference
    Actor zaxActor = zaxSpeaker as Actor
    Faction playerFact = Game.GetFormFromFile(0x0001C21C, "Fallout4.esm") as Faction
    if zaxSpeaker != None
        if zaxSpeaker.IsDisabled()
            zaxSpeaker.EnableNoWait()
        endif
        if !bZAXSpeakerMovedV2 && (!inWestTekPre || zaxSpeaker.GetPositionX() < 3400.0)
            zaxSpeaker.SetPosition(3736.0, 5692.0, 288.5)
            zaxSpeaker.SetAngle(0.0, 0.0, 270.0)
            bZAXSpeakerMovedV2 = True
        endif
        if zaxActor != None
            if playerFact != None && zaxActor.IsInFaction(playerFact)
                zaxActor.RemoveFromFaction(playerFact)
            endif
            zaxActor.SetValue(Game.GetAggressionAV(), 0.0)
            zaxActor.SetValue(Game.GetConfidenceAV(), 0.0)
            if zaxActor.IsInCombat()
                zaxActor.StopCombat()
                zaxActor.StopCombatAlarm()
            endif
        endif
        RegisterForRemoteEvent(zaxSpeaker, "OnActivate")
    endif
    int rIdx = 0
    while rIdx < 4
        int robotFID = 0x00002811 + rIdx
        if rIdx == 3
            robotFID = 0x000035D2
        endif
        Actor botAct = Game.GetFormFromFile(robotFID, "Vault13Chronicles.esp") as Actor
        if botAct != None && !botAct.IsDead()
            botAct.SetValue(Game.GetAggressionAV(), 1.0)
            if zaxActor != None && botAct.IsInCombat() && botAct.GetCombatTarget() == zaxActor
                botAct.StopCombat()
                botAct.StopCombatAlarm()
                botAct.EvaluatePackage()
            endif
        endif
        rIdx += 1
    endwhile

    ObjectReference vaultDoor = Game.GetFormFromFile(0x00002838, "Vault13Chronicles.esp") as ObjectReference
    Form hitDoorBase = Game.GetFormFromFile(0x0003D773, "Fallout4.esm")
    if hitDoorBase != None
        int ldIdx = 0
        while ldIdx < 3
            ObjectReference legacyDoor = Game.FindClosestReferenceOfType(hitDoorBase, 3072.0, 5760.0, 512.0, 24.0)
            if legacyDoor != None && legacyDoor != vaultDoor && !legacyDoor.IsDisabled()
                legacyDoor.DisableNoWait(False)
            else
                ldIdx = 3
            endif
            ldIdx += 1
        endwhile
    endif

    ObjectReference vaultLight = Game.GetFormFromFile(0x00002839, "Vault13Chronicles.esp") as ObjectReference
    if vaultLight != None && vaultLight.IsDisabled()
        vaultLight.EnableNoWait()
    endif

    ObjectReference oldZaxSafe = Game.GetFormFromFile(0x00002835, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference newZaxSafe = Game.GetFormFromFile(0x0000283B, "Vault13Chronicles.esp") as ObjectReference
    if newZaxSafe != None
        if oldZaxSafe != None && !oldZaxSafe.IsDisabled()
            if !oldZaxSafe.IsLocked()
                bZAXVaultUnlocked = True
            endif
            oldZaxSafe.DisableNoWait(False)
        endif
        if newZaxSafe.IsDisabled()
            newZaxSafe.EnableNoWait()
        endif
        if bZAXVaultUnlocked
            if newZaxSafe.IsLocked()
                newZaxSafe.Lock(False, False)
            endif
        else
            if !newZaxSafe.IsLocked()
                newZaxSafe.SetLockLevel(253)
                newZaxSafe.Lock(True, False)
            endif
        endif
        RegisterForRemoteEvent(newZaxSafe, "OnActivate")
    elseif oldZaxSafe != None
        if oldZaxSafe.IsDisabled()
            oldZaxSafe.EnableNoWait()
        endif
        if !bVaultMigratedV11 || oldZaxSafe.GetPositionX() > 3400.0 || oldZaxSafe.GetPositionZ() < 400.0
            oldZaxSafe.SetPosition(3120.0, 5865.0, 512.0)
            oldZaxSafe.SetAngle(0.0, 0.0, 90.0)
        endif
        if bZAXVaultUnlocked
            if oldZaxSafe.IsLocked()
                oldZaxSafe.Lock(False, False)
            endif
        else
            if !oldZaxSafe.IsLocked()
                oldZaxSafe.SetLockLevel(253)
                oldZaxSafe.Lock(True, False)
            endif
        endif
        RegisterForRemoteEvent(oldZaxSafe, "OnActivate")
    endif

    if vaultDoor != None
        if vaultDoor.IsDisabled()
            vaultDoor.EnableNoWait()
        endif
        if bZAXVaultUnlocked
            if vaultDoor.IsLocked()
                vaultDoor.Lock(False, False)
            endif
            vaultDoor.SetOpen(True)
        else
            if !vaultDoor.IsLocked()
                vaultDoor.SetLockLevel(253)
                vaultDoor.Lock(True, False)
            endif
            vaultDoor.SetOpen(False)
        endif
        RegisterForRemoteEvent(vaultDoor, "OnActivate")
    endif
    bVaultMigratedV11 = True
EndFunction

bool Function RescueLostHillsGuard(Actor akGuard, ObjectReference akAnchor, float afTargetX, float afTargetY, float afOffX, float afOffY, float afAngZ, bool abForce3DReset, bool abRebuildHavok = False)
    if akGuard == None || akGuard.IsDead()
        return False
    endif
    if akGuard.IsInCombat() || akGuard.IsInDialogueWithPlayer() || akGuard.IsTalking()
        return False
    endif
    WorldSpace ws2161 = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    float gx = akGuard.GetPositionX()
    float gy = akGuard.GetPositionY()
    float gz = akGuard.GetPositionZ()
    bool outOfBounds = (gz < 96.0 || gz > 138.0 || Math.Abs(gx - afTargetX) > 40.0 || Math.Abs(gy - afTargetY) > 40.0)
    if !akGuard.Is3DLoaded()
        if outOfBounds || !bLostHillsGuardsResetV2
            if akAnchor != None
                akGuard.MoveTo(akAnchor, afOffX, afOffY, 2.0, False)
            else
                akGuard.SetPosition(afTargetX, afTargetY, 122.0)
            endif
            akGuard.SetAngle(0.0, 0.0, afAngZ)
        endif
        return False
    endif
    if abRebuildHavok
        akGuard.DisableNoWait(False)
        Utility.Wait(0.15)
        akGuard.EnableNoWait(False)
        if akAnchor != None
            akGuard.MoveTo(akAnchor, afOffX, afOffY, 2.0, False)
        else
            akGuard.SetPosition(afTargetX, afTargetY, 122.0)
        endif
        akGuard.SetAngle(0.0, 0.0, afAngZ)
        akGuard.EvaluatePackage()
        return True
    endif
    if outOfBounds || abForce3DReset
        if akAnchor != None
            akGuard.MoveTo(akAnchor, afOffX, afOffY, 2.0, False)
        else
            akGuard.SetPosition(afTargetX, afTargetY, 122.0)
        endif
        akGuard.SetAngle(0.0, 0.0, afAngZ)
        akGuard.EvaluatePackage()
    endif
    return True
EndFunction

bool Function RescueWestTekSentry(Actor akSentry, ObjectReference akAnchor, bool abRebuildHavok = False)
    if akSentry == None || akSentry.IsDead()
        return False
    endif
    float sx = akSentry.GetPositionX()
    float sy = akSentry.GetPositionY()
    float sz = akSentry.GetPositionZ()
    bool inBunkerWall = (sx >= 31090.0 && sx <= 32030.0 && sy >= -33430.0 && sy <= -32780.0)
    bool atOldWall = (Math.Abs(sx - 31180.0) < 240.0 && Math.Abs(sy + 33680.0) < 240.0)
    bool isSunken = (sz < 113.0 || sz > 230.0)
    bool outOfBounds = (inBunkerWall || atOldWall || isSunken || Math.Abs(sx - 31500.0) > 650.0 || Math.Abs(sy + 33920.0) > 650.0)
    if !akSentry.Is3DLoaded()
        if outOfBounds || !bWestTekSentryRelocatedV2
            if akAnchor != None
                akSentry.MoveTo(akAnchor, 0.0, -70.0, 4.0, False)
            else
                akSentry.SetPosition(31500.0, -33920.0, 124.0)
            endif
            akSentry.SetAngle(0.0, 0.0, 180.0)
            bWestTekSentryRelocatedV2 = True
        endif
        return False
    endif
    bool inCombatNow = akSentry.IsInCombat()
    if abRebuildHavok || isSunken || inBunkerWall || (!inCombatNow && (!bWestTekSentryRelocatedV2 && atOldWall))
        float targetOffX = 0.0
        float targetOffY = -70.0
        if inCombatNow && !inBunkerWall && !atOldWall && Math.Abs(sx - 31500.0) <= 500.0 && Math.Abs(sy + 33920.0) <= 500.0
            targetOffX = sx - 31500.0
            targetOffY = sy - (-33850.0)
        endif
        akSentry.DisableNoWait(False)
        Utility.Wait(0.15)
        akSentry.EnableNoWait(False)
        if akAnchor != None
            akSentry.MoveTo(akAnchor, targetOffX, targetOffY, 4.0, False)
        else
            akSentry.SetPosition(31500.0 + targetOffX, -33850.0 + targetOffY, 124.0)
        endif
        if !inCombatNow
            akSentry.SetAngle(0.0, 0.0, 180.0)
        endif
        akSentry.EvaluatePackage()
        V13WastelandCreatureAIScript sAI = (akSentry as ObjectReference) as V13WastelandCreatureAIScript
        if sAI != None
            sAI.InitCreatureAI()
        endif
        bWestTekSentryRelocatedV2 = True
        return True
    endif
    if !inCombatNow && outOfBounds
        if akAnchor != None
            akSentry.MoveTo(akAnchor, 0.0, -70.0, 4.0, False)
        else
            akSentry.SetPosition(31500.0, -33920.0, 124.0)
        endif
        akSentry.SetAngle(0.0, 0.0, 180.0)
        akSentry.EvaluatePackage()
        bWestTekSentryRelocatedV2 = True
    endif
    return True
EndFunction

Function RefreshGlowSettlementLayout()
    Actor pGlow = Game.GetPlayer()
    WorldSpace caliGlow = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if pGlow == None || caliGlow == None || pGlow.GetWorldSpace() != caliGlow
        return
    endif
    Form noteBase = Game.GetFormFromFile(0x0000114D, "Vault13Chronicles.esp")
    if noteBase != None
        ObjectReference noteRef = Game.FindClosestReferenceOfType(noteBase, -24860.0, -7740.0, 120.0, 400.0)
        if noteRef != None && noteRef.Is3DLoaded() && noteRef.GetContainer() == None
            if Math.Abs(noteRef.GetPositionX() + 24890.0) > 25.0 || Math.Abs(noteRef.GetPositionY() + 7744.0) > 25.0 || noteRef.GetPositionZ() < 166.0 || noteRef.GetPositionZ() > 186.0
                noteRef.SetPosition(-24890.0, -7744.0, 176.5)
                noteRef.SetAngle(0.0, 0.0, 0.0)
            endif
            noteRef.SetMotionType(noteRef.Motion_Keyframed, False)
        endif
    endif

    ObjectReference ftLh = Game.GetFormFromFile(0x00003518, "Vault13Chronicles.esp") as ObjectReference
    if ftLh != None
        if Math.Abs(ftLh.GetPositionX() - (-24500.0)) > 4.0 || Math.Abs(ftLh.GetPositionY() - (-7680.0)) > 4.0 || Math.Abs(ftLh.GetPositionZ() - 120.0) > 4.0
            ftLh.SetPosition(-24500.0, -7680.0, 120.0)
            ftLh.SetAngle(0.0, 0.0, 0.0)
        endif
    endif
    Actor cabbotAct = Game.GetFormFromFile(0x000035D0, "Vault13Chronicles.esp") as Actor
    Actor talusAct = Game.GetFormFromFile(0x000035D1, "Vault13Chronicles.esp") as Actor
    bool forceResetNow = !bLostHillsGuardsResetV2
    bool rebuildHavokNow = !bLostHillsGuardsHavokRebuiltV3
    bool cabbotChecked = RescueLostHillsGuard(cabbotAct, ftLh, -24660.0, -7840.0, -160.0, -160.0, 150.0, forceResetNow, rebuildHavokNow)
    bool talusChecked = RescueLostHillsGuard(talusAct, ftLh, -24340.0, -7840.0, 160.0, -160.0, 210.0, forceResetNow, rebuildHavokNow)
    if cabbotChecked && talusChecked
        bLostHillsGuardsResetV2 = True
        bLostHillsGuardsHavokRebuiltV3 = True
    endif
    RefreshLostHillsGuardOutfits(cabbotAct, talusAct)
    ObjectReference ftGlow = Game.GetFormFromFile(0x0000351F, "Vault13Chronicles.esp") as ObjectReference
    if ftGlow != None
        if Math.Abs(ftGlow.GetPositionX() - 31500.0) > 4.0 || Math.Abs(ftGlow.GetPositionY() - (-33850.0)) > 4.0 || Math.Abs(ftGlow.GetPositionZ() - 120.0) > 4.0
            ftGlow.SetPosition(31500.0, -33850.0, 120.0)
            ftGlow.SetAngle(0.0, 0.0, 0.0)
        endif
    endif
    Actor sentryAct = Game.GetFormFromFile(0x000035D2, "Vault13Chronicles.esp") as Actor
    if RescueWestTekSentry(sentryAct, ftGlow, !bWestTekSentryHavokRebuiltV3)
        bWestTekSentryHavokRebuiltV3 = True
    endif
EndFunction

Function SilenceGlowActorsExcept(Actor akSpeaker)
    Topic stopTopic = Game.GetFormFromFile(0x00004003, "Vault13Chronicles.esp") as Topic
    if stopTopic == None
        return
    endif
    Actor cabbotAct = Game.GetFormFromFile(0x000035D0, "Vault13Chronicles.esp") as Actor
    Actor talusAct = Game.GetFormFromFile(0x000035D1, "Vault13Chronicles.esp") as Actor
    if cabbotAct != None && cabbotAct != akSpeaker && cabbotAct.IsTalking()
        cabbotAct.Say(stopTopic, None, false, None)
    endif
    if talusAct != None && talusAct != akSpeaker && talusAct.IsTalking()
        talusAct.Say(stopTopic, None, false, None)
    endif
EndFunction

Function ClearStuckWestTekRadiation(Actor akPlayer)
    if akPlayer == None || !akPlayer.Is3DLoaded() || Utility.IsInMenuMode()
        return
    endif
    Spell radLight = Game.GetFormFromFile(0x0009252C, "Fallout4.esm") as Spell
    Spell radStrong = Game.GetFormFromFile(0x0009253D, "Fallout4.esm") as Spell
    MagicEffect radMgef = Game.GetFormFromFile(0x0009252A, "Fallout4.esm") as MagicEffect
    bool hadStuckEffect = (radMgef != None && akPlayer.HasMagicEffect(radMgef))
    if hadStuckEffect
        akPlayer.InterruptCast()
        if radLight != None
            akPlayer.DispelSpell(radLight)
            akPlayer.RemoveSpell(radLight)
        endif
        if radStrong != None
            akPlayer.DispelSpell(radStrong)
            akPlayer.RemoveSpell(radStrong)
        endif
    endif
    if !bStuckRadPurgedV1 || hadStuckEffect
        bStuckRadPurgedV1 = True
        ActorValue radsAV = Game.GetFormFromFile(0x000002E1, "Fallout4.esm") as ActorValue
        if radsAV != None && akPlayer.GetValue(radsAV) > 0.0
            Cell westTekCell = Game.GetFormFromFile(0x00002800, "Vault13Chronicles.esp") as Cell
            if hadStuckEffect || westTekCell == None || akPlayer.GetParentCell() != westTekCell
                akPlayer.RestoreValue(radsAV, akPlayer.GetValue(radsAV))
            endif
        endif
    endif
EndFunction

Function CheckWestTekRadiationLoop()
    Actor player = Game.GetPlayer()
    Cell westTekCell = Game.GetFormFromFile(0x00002800, "Vault13Chronicles.esp") as Cell
    if player == None || westTekCell == None || player.GetParentCell() != westTekCell
        bRadWarningShown = False
        CancelTimer(98)
        ClearStuckWestTekRadiation(player)
        return
    endif
    ClearStuckWestTekRadiation(player)
    if !bRadWarningShown
        bRadWarningShown = True
        Debug.Notification("[El Resplandor — West Tek] ¡Alerta de radiación gama! Equipa un Traje NBQ (taquilla de entrada), usa Rad-X o repara el Generador Auxiliar.")
    endif
    Form hazmat = Game.GetFormFromFile(0x000CEAC4, "Fallout4.esm")
    bool fullyShielded = player.IsInPowerArmor() || (hazmat != None && player.IsEquipped(hazmat))
    if !fullyShielded && !player.IsDead() && !Utility.IsInMenuMode()
        ActorValue radsAV = Game.GetFormFromFile(0x000002E1, "Fallout4.esm") as ActorValue
        ActorValue radResAV = Game.GetFormFromFile(0x000002EA, "Fallout4.esm") as ActorValue
        if radsAV != None
            float baseRads = 15.0
            if bWestTekPowerRestored
                baseRads = 4.0
            endif
            float radRes = 0.0
            if radResAV != None
                radRes = player.GetValue(radResAV)
            endif
            float resMult = 1.0
            if radRes > 0.0
                resMult = 100.0 / (100.0 + radRes)
            endif
            if resMult < 0.05
                resMult = 0.05
            endif
            player.DamageValue(radsAV, baseRads * resMult)
        endif
    endif
    if bWestTekPowerRestored
        StartTimer(9.0, 98)
    else
        StartTimer(5.0, 98)
    endif
EndFunction

Function RepairWestTekGenerator()
    if bWestTekPowerRestored
        Debug.Notification("[West Tek — Energía Auxiliar] El reactor auxiliar y los depuradores antirradiación ya operan al 100%.")
        NotifyWestTekZAXQuest(True)
        return
    endif
    bWestTekPowerRestored = True
    PrepareWestTekFacilityState()
    Game.RewardPlayerXP(150, False)
    Debug.Notification("[West Tek] ¡Generador Auxiliar reparado! Depuradores activos (radiación reducida) y supercomputadora ZAX 1.2 en línea (+150 XP).")
    NotifyWestTekZAXQuest(True)
EndFunction

Function DownloadMaxsonAndFEVLogs()
    Actor player = Game.GetPlayer()
    Form maxsonBook = Game.GetFormFromFile(0x00001520, "Vault13Chronicles.esp")
    Form fevBook = Game.GetFormFromFile(0x00001521, "Vault13Chronicles.esp")
    if player != None
        if maxsonBook != None && player.GetItemCount(maxsonBook) == 0
            player.AddItem(maxsonBook, 1, False)
        endif
        if fevBook != None && player.GetItemCount(fevBook) == 0
            player.AddItem(fevBook, 1, False)
        endif
    endif
    if !bFEVLogsDownloaded
        bFEVLogsDownloaded = True
        Game.RewardPlayerXP(100, False)
        Debug.Notification("[Archivo West Tek] Registros originales del Proyecto VEF y Diario del Capitán Roger Maxson (2077) descargados (+100 XP).")
    else
        Debug.Notification("[Archivo West Tek] Copias de los archivos del Proyecto VEF y de Roger Maxson verificadas en tu Pip-Boy.")
    endif
    NotifyWestTekZAXQuest(True)
EndFunction

Function GrantZAXSterilityHolodisk()
    Actor player = Game.GetPlayer()
    Form zaxHolo = Game.GetFormFromFile(0x00001523, "Vault13Chronicles.esp")
    if player != None && zaxHolo != None && player.GetItemCount(zaxHolo) == 0
        player.AddItem(zaxHolo, 1, False)
    endif
    if !bZAXHoloGranted
        bZAXHoloGranted = True
        Debug.Notification("[ZAX 1.2] Holodisco de Simulación Genética VEF añadido al inventario (útil para Vree y La Catedral).")
    endif
EndFunction

Function UnlockZAXHighSecurityVault(bool abViaChess)
    ObjectReference vaultDoor = Game.GetFormFromFile(0x00002838, "Vault13Chronicles.esp") as ObjectReference
    if vaultDoor != None
        if vaultDoor.IsDisabled()
            vaultDoor.EnableNoWait()
        endif
        if vaultDoor.IsLocked()
            vaultDoor.Lock(False, False)
        endif
        vaultDoor.SetOpen(True)
    endif
    ObjectReference vaultLight = Game.GetFormFromFile(0x00002839, "Vault13Chronicles.esp") as ObjectReference
    if vaultLight != None && vaultLight.IsDisabled()
        vaultLight.EnableNoWait()
    endif
    ObjectReference oldZaxSafe = Game.GetFormFromFile(0x00002835, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference zaxSafe = GetActiveZAXVaultSafe()
    if oldZaxSafe != None && zaxSafe != oldZaxSafe && !oldZaxSafe.IsDisabled()
        oldZaxSafe.DisableNoWait(False)
    endif
    if zaxSafe != None
        if zaxSafe.IsDisabled()
            zaxSafe.EnableNoWait()
        endif
        if zaxSafe == oldZaxSafe && (!bVaultMigratedV11 || zaxSafe.GetPositionX() > 3400.0 || zaxSafe.GetPositionZ() < 400.0)
            zaxSafe.SetPosition(3120.0, 5865.0, 512.0)
            zaxSafe.SetAngle(0.0, 0.0, 90.0)
        endif
        bVaultMigratedV11 = True
        if zaxSafe.IsLocked()
            zaxSafe.Lock(False, False)
        endif
        Form protoWeap = Game.GetFormFromFile(0x00001580, "Vault13Chronicles.esp")
        Form plasmaGun = Game.GetFormFromFile(0x00100AE9, "Fallout4.esm")
        Form zaxHolo = Game.GetFormFromFile(0x00001523, "Vault13Chronicles.esp")
        Form plasmaAmmo = Game.GetFormFromFile(0x0001DBB7, "Fallout4.esm")
        Form fusionCell = Game.GetFormFromFile(0x000C1897, "Fallout4.esm")
        Form fCore = Game.GetFormFromFile(0x00075FE4, "Fallout4.esm")
        Form radaway = Game.GetFormFromFile(0x00023742, "Fallout4.esm")
        Form radx = Game.GetFormFromFile(0x00024057, "Fallout4.esm")
        Actor playerRef = Game.GetPlayer()
        if protoWeap != None && zaxSafe.GetItemCount(protoWeap) == 0 && (playerRef == None || playerRef.GetItemCount(protoWeap) == 0)
            zaxSafe.AddItem(protoWeap, 1, True)
        endif
        if plasmaGun != None && zaxSafe.GetItemCount(plasmaGun) == 0 && (playerRef == None || playerRef.GetItemCount(plasmaGun) == 0)
            zaxSafe.AddItem(plasmaGun, 1, True)
        endif
        if zaxHolo != None && zaxSafe.GetItemCount(zaxHolo) == 0 && (playerRef == None || playerRef.GetItemCount(zaxHolo) == 0)
            zaxSafe.AddItem(zaxHolo, 1, True)
        endif
        if plasmaAmmo != None && zaxSafe.GetItemCount(plasmaAmmo) == 0
            zaxSafe.AddItem(plasmaAmmo, 80, True)
        endif
        if fusionCell != None && zaxSafe.GetItemCount(fusionCell) == 0
            zaxSafe.AddItem(fusionCell, 80, True)
        endif
        if fCore != None && zaxSafe.GetItemCount(fCore) == 0
            zaxSafe.AddItem(fCore, 3, True)
        endif
        if radaway != None && zaxSafe.GetItemCount(radaway) == 0
            zaxSafe.AddItem(radaway, 4, True)
        endif
        if radx != None && zaxSafe.GetItemCount(radx) == 0
            zaxSafe.AddItem(radx, 4, True)
        endif
    endif
    if bZAXVaultUnlocked
        NotifyWestTekZAXQuest(True)
        return
    endif
    bZAXVaultUnlocked = True
    bZAXUplinkAuthorized = True
    bZAXConversed = True
    Game.RewardPlayerXP(300, False)
    if abViaChess
        Debug.Notification("[ZAX 1.2] «Jaque mate impresionante, humano.» ¡Cámara Acorazada Experimental abierta en la galería superior! (+300 XP)")
    else
        Debug.Notification("[ZAX 1.2] Protocolo de emergencia aceptado. ¡Cámara Acorazada Experimental abierta en la galería superior! (+300 XP)")
    endif
    NotifyWestTekZAXQuest(True)
EndFunction

Function QueryZAXPhilosophy()
    if !bWestTekPowerRestored
        bPendingLowPowerMsg = True
        NotifyWestTekZAXQuest(True)
        StartTimer(0.25, 93)
        return
    endif
    bZAXUplinkAuthorized = True
    bPendingVoiceStart = True
    NotifyWestTekZAXQuest(True)
    StartTimer(0.25, 93)
EndFunction

Function PlayChessWithZAX()
    if !bWestTekPowerRestored
        bPendingLowPowerMsg = True
        NotifyWestTekZAXQuest(True)
        StartTimer(0.25, 93)
        return
    endif
    bZAXUplinkAuthorized = True
    bPendingChessMatch = True
    NotifyWestTekZAXQuest(True)
    StartTimer(0.25, 93)
EndFunction

Function OverrideZAXSecurityVault()
    if !bWestTekPowerRestored
        bPendingLowPowerMsg = True
        NotifyWestTekZAXQuest(True)
        StartTimer(0.25, 93)
        return
    endif
    bZAXUplinkAuthorized = True
    bZAXConversed = True
    if bZAXVaultUnlocked
        UnlockZAXHighSecurityVault(False)
        pendingOverrideMsg = 1
        StartTimer(0.25, 93)
        return
    endif
    Actor player = Game.GetPlayer()
    ActorValue intAV = Game.GetFormFromFile(0x000002C6, "Fallout4.esm") as ActorValue
    Perk sciPerk = Game.GetFormFromFile(0x000264D9, "Fallout4.esm") as Perk
    Form keycardBase = Game.GetFormFromFile(0x00001512, "Vault13Chronicles.esp")
    bool hasInt = (player != None && intAV != None && player.GetValue(intAV) >= 7.0)
    bool hasSci = (player != None && sciPerk != None && player.HasPerk(sciPerk))
    bool hasKey = (player != None && keycardBase != None && player.GetItemCount(keycardBase) > 0)
    if hasKey || hasSci || hasInt
        GrantZAXSterilityHolodisk()
        UnlockZAXHighSecurityVault(False)
        pendingOverrideMsg = 2
    else
        pendingOverrideMsg = 3
    endif
    StartTimer(0.25, 93)
EndFunction

Function RunInteractiveZAXChessMatch()
    if bZAXChessWon
        if !bZAXVaultUnlocked
            UnlockZAXHighSecurityVault(True)
        endif
        Debug.MessageBox("ZAX 1.2 — AJEDREZ TÁCTICO\n\n«Ya me derrotaste limpiamente con el Mate de Anastasia, humano. La Cámara Acorazada Experimental en la galería superior permanece abierta de par en par.»")
        return
    endif
    Actor player = Game.GetPlayer()
    ActorValue intAV = Game.GetFormFromFile(0x000002C6, "Fallout4.esm") as ActorValue
    Perk sciPerk = Game.GetFormFromFile(0x000264D9, "Fallout4.esm") as Perk
    bool hasInt = (player != None && intAV != None && player.GetValue(intAV) >= 7.0)
    bool hasSci = (player != None && sciPerk != None && player.HasPerk(sciPerk))

    Message chessTurn1 = Game.GetFormFromFile(0x000011C8, "Vault13Chronicles.esp") as Message
    Message chessTurn2 = Game.GetFormFromFile(0x000011C9, "Vault13Chronicles.esp") as Message
    if chessTurn1 == None || chessTurn2 == None
        if hasInt || hasSci
            bZAXChessWon = True
            GrantZAXSterilityHolodisk()
            UnlockZAXHighSecurityVault(True)
        endif
        return
    endif

    int c1 = chessTurn1.Show(0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
    if c1 == 0
        int c2 = chessTurn2.Show(0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
        if c2 == 0
            bZAXChessWon = True
            GrantZAXSterilityHolodisk()
            UnlockZAXHighSecurityVault(True)
            Debug.MessageBox("ZAX 1.2 — ¡JAQUE MATE DE ANASTASIA (1. Dxh7+ Rxh7 2. Th3#)! \n\n«Movimientos magistrales, humano. Mis heurísticas reconocen una derrota absoluta.» (+300 XP)\n\nZAX 1.2 ha abierto la compuerta acristalada de la Cámara Acorazada Experimental en la galería superior (Prototipo de Rifle de Plasma YK42-WT, Rifle de Plasma, Holodisco VEF de ZAX y células/núcleos de fusión).")
        elseif c2 == 1
            Debug.MessageBox("ZAX 1.2 — PARTIDA DE AJEDREZ (REFUTACIÓN)\n\nZAX 1.2: «2. Cf5+? permite que mi Rey escape a g8 (2... Rg8). Tu sacrificio de Dama queda sin remate.»\n\nPuedes reintentar el duelo táctico en cualquier momento desde la Consola Maestra.")
        elseif c2 == 2
            Debug.MessageBox("ZAX 1.2 — PARTIDA DE AJEDREZ (REFUTACIÓN)\n\nZAX 1.2: «2. Tg3+? queda bloqueado por 2... Dh6! y mantengo ventaja material decisiva.»\n\nPuedes reintentar el duelo táctico en cualquier momento desde la Consola Maestra.")
        else
            Debug.Notification("[ZAX 1.2] Partida de ajedrez aplazada. Vuelve a la Consola Maestra cuando quieras.")
        endif
    elseif c1 == 1
        Debug.MessageBox("ZAX 1.2 — PARTIDA DE AJEDREZ (REFUTACIÓN)\n\nZAX 1.2: «1. Th3+? es un error táctico: mi Dama desde b2 juega 1... Dh6!, clavando tu Torre contra tu propia Dama.»\n\nVuelve a operar la Consola Maestra para intentarlo de nuevo.")
    elseif c1 == 2
        Debug.MessageBox("ZAX 1.2 — PARTIDA DE AJEDREZ (REFUTACIÓN)\n\nZAX 1.2: «1. Cg6+? falla ante 1... fxg6! Abres la casilla f7 y capturas una pieza sin compensación.»\n\nVuelve a operar la Consola Maestra para intentarlo de nuevo.")
    elseif c1 == 3
        if hasInt || hasSci
            bZAXChessWon = True
            GrantZAXSterilityHolodisk()
            UnlockZAXHighSecurityVault(True)
            Debug.MessageBox("ZAX 1.2 — ¡JAQUE MATE DE ANASTASIA CALCULADO (INT 7+ / CIENCIA)!\n\n«Has ejecutado la variante 1. Dxh7+!! Rxh7 2. Th3# sin vacilación. Mis heurísticas reconocen la derrota.» (+300 XP)\n\nLa compuerta de la Cámara Acorazada Experimental en la galería superior se ha abierto con el Prototipo de Plasma YK42-WT.")
        else
            Debug.MessageBox("ZAX 1.2 — CÁLCULO AUTOMÁTICO INSUFICIENTE\n\nNecesitas Inteligencia 7+ o el extra Ciencia para que tu análisis iguale al de ZAX automáticamente (puedes usar unos Mentats de la Taquilla de Descontaminación).\n\n¡O bien elige la Opción 1 en el tablero (1. Dxh7+!!) para resolver el sacrificio de Dama por ti mismo!")
        endif
    else
        Debug.Notification("[ZAX 1.2] Partida de ajedrez aplazada.")
    endif
EndFunction

Function ProcessZAXPendingAction(int aiAction)
    if aiAction == 1
        QueryZAXPhilosophy()
    elseif aiAction == 2
        PlayChessWithZAX()
    elseif aiAction == 3
        OverrideZAXSecurityVault()
    endif
EndFunction

Function SetupGlowListeners(bool abRefreshLayout = True)
    if Self.IsCompleted() || Self.GetStage() >= 40 || Self.IsStageDone(40) || bRewardGranted
        bRewardGranted = True
        bItemDelivered = True
        bHoloRecovered = True
        bHoloSeeded = True
        Self.CompleteAllObjectives()
        if !Self.IsCompleted()
            Self.CompleteQuest()
        endif
    else
        if !Self.IsRunning()
            Self.Start()
        endif
        if Self.GetStage() < 10
            Self.SetStage(10)
        endif
    endif
    ForceAllGlowAliases()

    Actor player = Game.GetPlayer()
    Cell westTekCell = Game.GetFormFromFile(0x00002800, "Vault13Chronicles.esp") as Cell
    WorldSpace caliWorld = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    bool inWestTek = (player != None && westTekCell != None && player.GetParentCell() == westTekCell)
    bool inCali = (player != None && caliWorld != None && player.GetWorldSpace() == caliWorld)

    if inWestTek && Self.GetStage() == 20 && !bHoloRecovered && !Self.IsCompleted() && !Self.IsStageDone(40) && !bRewardGranted
        Self.SetStage(22)
    endif

    RegisterWestTekTerminalListeners()

    if inWestTek || (abRefreshLayout && inCali)
        PrepareWestTekFacilityState()
    else
        ObjectReference allenObj = Game.GetFormFromFile(0x00002810, "Vault13Chronicles.esp") as ObjectReference
        if allenObj != None
            RegisterForRemoteEvent(allenObj, "OnActivate")
            RegisterForRemoteEvent(allenObj, "OnItemRemoved")
        endif
        ObjectReference zaxPreRef = Game.GetFormFromFile(0x00002815, "Vault13Chronicles.esp") as ObjectReference
        if zaxPreRef != None
            RegisterForRemoteEvent(zaxPreRef, "OnActivate")
        endif
        ObjectReference zaxSafePreRef = GetActiveZAXVaultSafe()
        if zaxSafePreRef != None
            RegisterForRemoteEvent(zaxSafePreRef, "OnActivate")
        endif
        ObjectReference vaultDoorPreRef = Game.GetFormFromFile(0x00002838, "Vault13Chronicles.esp") as ObjectReference
        if vaultDoorPreRef != None
            RegisterForRemoteEvent(vaultDoorPreRef, "OnActivate")
        endif
    endif
    if abRefreshLayout && (inWestTek || inCali)
        RefreshGlowSettlementLayout()
    endif

    if inWestTek || Self.GetStage() >= 20 || Self.IsCompleted()
        NotifyWestTekZAXQuest(inWestTek)
    endif

    Form holoBase = Game.GetFormFromFile(0x00001454, "Vault13Chronicles.esp")
    Self.RemoveAllInventoryEventFilters()
    if holoBase != None
        Self.AddInventoryEventFilter(holoBase)
    endif
    if player != None
        RegisterForRemoteEvent(player, "OnPlayerLoadGame")
        RegisterForRemoteEvent(player, "OnLocationChange")
        if holoBase != None
            RegisterForRemoteEvent(player as ObjectReference, "OnItemAdded")
        endif
    endif

    ObjectReference cabbotRef = Game.GetFormFromFile(0x000035D0, "Vault13Chronicles.esp") as ObjectReference
    if cabbotRef != None
        RegisterForRemoteEvent(cabbotRef, "OnActivate")
    endif
    ObjectReference talusRef = Game.GetFormFromFile(0x000035D1, "Vault13Chronicles.esp") as ObjectReference
    if talusRef != None
        RegisterForRemoteEvent(talusRef, "OnActivate")
    endif
    Actor sentryRef = Game.GetFormFromFile(0x000035D2, "Vault13Chronicles.esp") as Actor
    if sentryRef != None
        RegisterForRemoteEvent(sentryRef, "OnDeath")
        RegisterForRemoteEvent(sentryRef as ObjectReference, "OnActivate")
        RegisterForRemoteEvent(sentryRef as ObjectReference, "OnItemRemoved")
        if abRefreshLayout && (inWestTek || inCali)
            V13WastelandCreatureAIScript sentryAI = (sentryRef as ObjectReference) as V13WastelandCreatureAIScript
            if sentryAI != None
                sentryAI.InitCreatureAI()
            endif
        endif
        if bHoloRecovered || bItemDelivered || bRewardGranted || Self.IsStageDone(40) || Self.GetStage() >= 25 || (player != None && holoBase != None && player.GetItemCount(holoBase) > 0)
            bHoloRecovered = True
            bHoloSeeded = True
            if holoBase != None && sentryRef.GetItemCount(holoBase) > 0
                sentryRef.RemoveItem(holoBase, sentryRef.GetItemCount(holoBase), True)
            endif
        endif
    endif

    if inWestTek
        StartTimer(1.5, 98)
    endif
EndFunction

Event OnInit()
    SetupGlowListeners(False)
    Actor player = Game.GetPlayer()
    Cell westTekCell = Game.GetFormFromFile(0x00002800, "Vault13Chronicles.esp") as Cell
    WorldSpace caliWorld = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if player != None && ((westTekCell != None && player.GetParentCell() == westTekCell) || (caliWorld != None && player.GetWorldSpace() == caliWorld))
        StartTimer(2.5, 96)
    endif
EndEvent

Event OnQuestInit()
    SetupGlowListeners(False)
    Actor player = Game.GetPlayer()
    Cell westTekCell = Game.GetFormFromFile(0x00002800, "Vault13Chronicles.esp") as Cell
    WorldSpace caliWorld = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if player != None && ((westTekCell != None && player.GetParentCell() == westTekCell) || (caliWorld != None && player.GetWorldSpace() == caliWorld))
        StartTimer(2.5, 96)
    endif
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    SetupGlowListeners(False)
    Actor player = Game.GetPlayer()
    Cell westTekCell = Game.GetFormFromFile(0x00002800, "Vault13Chronicles.esp") as Cell
    WorldSpace caliWorld = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if player != None && ((westTekCell != None && player.GetParentCell() == westTekCell) || (caliWorld != None && player.GetWorldSpace() == caliWorld))
        StartTimer(2.5, 96)
    endif
    StartTimer(3.5, 99)
EndEvent

Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
    SetupGlowListeners()
    CheckWestTekRadiationLoop()
    StartTimer(1.0, 97)
    Actor player = Game.GetPlayer()
    Cell westTekCell = Game.GetFormFromFile(0x00002800, "Vault13Chronicles.esp") as Cell
    if player != None && westTekCell != None && player.GetParentCell() == westTekCell
        StartTimer(1.5, 96)
    endif
EndEvent

Function NotifyGlowHolodiskRecovered()
    if bHoloRecovered
        return
    endif
    bHoloRecovered = True
    bHoloSeeded = True
    Actor sentryRef = Game.GetFormFromFile(0x000035D2, "Vault13Chronicles.esp") as Actor
    Actor allenCorpse = Game.GetFormFromFile(0x00002810, "Vault13Chronicles.esp") as Actor
    Form holoBase = Game.GetFormFromFile(0x00001454, "Vault13Chronicles.esp")
    if sentryRef != None && holoBase != None && sentryRef.GetItemCount(holoBase) > 0
        sentryRef.RemoveItem(holoBase, sentryRef.GetItemCount(holoBase), True)
    endif
    if allenCorpse != None && holoBase != None && allenCorpse.GetItemCount(holoBase) > 0
        allenCorpse.RemoveItem(holoBase, allenCorpse.GetItemCount(holoBase), True)
    endif
    if Self.GetStage() < 25
        Self.SetStage(25)
    endif
    SetupGlowListeners()
EndFunction

Function UnlockLostHillsBunkerForInitiate()
    Quest q3 = Game.GetFormFromFile(0x00006002, "Vault13Chronicles.esp") as Quest
    V13Act3QuestScript act3S = q3 as V13Act3QuestScript
    if act3S != None
        act3S.NotifyLostHillsAdmitted()
    endif
    V13Act1QuestScript act1S = Game.GetFormFromFile(0x00004000, "Vault13Chronicles.esp") as V13Act1QuestScript
    if act1S != None
        act1S.SyncVault13ExpeditionDoors()
    endif
EndFunction

Function DeliverHolodiskToTalus()
    if bItemDelivered
        return
    endif
    bItemDelivered = True
    Actor player = Game.GetPlayer()
    Form holoBase = Game.GetFormFromFile(0x00001454, "Vault13Chronicles.esp")
    if holoBase != None && player.GetItemCount(holoBase) > 0
        player.RemoveItem(holoBase, 1, True)
    endif
    Form noteBase = Game.GetFormFromFile(0x0000114D, "Vault13Chronicles.esp")
    if noteBase != None && player.GetItemCount(noteBase) == 0
        player.AddItem(noteBase, 1, True)
    endif
    Form radaway = Game.GetFormFromFile(0x00023742, "Fallout4.esm")
    if radaway != None
        player.AddItem(radaway, 3, False)
    endif
    UnlockLostHillsBunkerForInitiate()
    if Self.GetStage() < 30
        Self.SetStage(30)
    endif
EndFunction

Event ObjectReference.OnItemAdded(ObjectReference akSender, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
    Form holoBase = Game.GetFormFromFile(0x00001454, "Vault13Chronicles.esp")
    if akBaseItem == holoBase
        NotifyGlowHolodiskRecovered()
    endif
EndEvent

Event ObjectReference.OnItemRemoved(ObjectReference akSender, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akDestContainer)
    Form holoBase = Game.GetFormFromFile(0x00001454, "Vault13Chronicles.esp")
    if akBaseItem == holoBase && akDestContainer == (Game.GetPlayer() as ObjectReference)
        NotifyGlowHolodiskRecovered()
    endif
EndEvent

Event Actor.OnDeath(Actor akSender, Actor akKiller)
    Actor sentryRef = Game.GetFormFromFile(0x000035D2, "Vault13Chronicles.esp") as Actor
    if akSender == sentryRef
        ForceAllGlowAliases()
        if Self.GetStage() == 20 && !bHoloRecovered
            Debug.Notification("[El Resplandor] ¡Centinela ZAX-WT01 destruido! Desciende por la escotilla del cráter al complejo West Tek para hallar al Sargento Dennis Allen.")
        endif
    endif
EndEvent

Event Terminal.OnMenuItemRun(Terminal akSender, int auiMenuItemID, ObjectReference akTerminalRef)
    if akSender == None
        return
    endif
    Terminal genTerm = Game.GetFormFromFile(0x00001535, "Vault13Chronicles.esp") as Terminal
    Terminal viroTerm = Game.GetFormFromFile(0x00001536, "Vault13Chronicles.esp") as Terminal
    Terminal zaxTerm = Game.GetFormFromFile(0x00001537, "Vault13Chronicles.esp") as Terminal
    if genTerm != None && akSender == genTerm && auiMenuItemID == 1
        RepairWestTekGenerator()
    elseif viroTerm != None && akSender == viroTerm && auiMenuItemID == 1
        DownloadMaxsonAndFEVLogs()
    elseif zaxTerm != None && akSender == zaxTerm
        if auiMenuItemID == 1
            QueryZAXPhilosophy()
        elseif auiMenuItemID == 2
            PlayChessWithZAX()
        elseif auiMenuItemID == 3
            OverrideZAXSecurityVault()
        endif
    endif
EndEvent

Event Scene.OnEnd(Scene akSender)
    Scene zaxScene = Game.GetFormFromFile(0x00013101, "Vault13Chronicles.esp") as Scene
    if zaxScene != None && akSender == zaxScene
        bZAXSceneObservedPlaying = False
        bZAXUplinkAuthorized = True
        bZAXConversed = True
        GrantZAXSterilityHolodisk()
        NotifyWestTekZAXQuest(True)
    endif
EndEvent

Event ObjectReference.OnActivate(ObjectReference akSender, ObjectReference akActionRef)
    if akActionRef != Game.GetPlayer()
        return
    endif
    ObjectReference cabbotRef = Game.GetFormFromFile(0x000035D0, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference talusRef = Game.GetFormFromFile(0x000035D1, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference sentryObjRef = Game.GetFormFromFile(0x000035D2, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference allenObjRef = Game.GetFormFromFile(0x00002810, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference zaxObjRef = Game.GetFormFromFile(0x00002815, "Vault13Chronicles.esp") as ObjectReference
    Form holoBase = Game.GetFormFromFile(0x00001454, "Vault13Chronicles.esp")
    Form keycardBase = Game.GetFormFromFile(0x00001512, "Vault13Chronicles.esp")
    Actor player = Game.GetPlayer()

    if akSender == allenObjRef
        Actor allenAct = allenObjRef as Actor
        if holoBase != None && player != None && player.GetItemCount(holoBase) == 0 && !bItemDelivered
            if allenAct != None && allenAct.GetItemCount(holoBase) > 0
                allenAct.RemoveItem(holoBase, allenAct.GetItemCount(holoBase), True)
            endif
            player.AddItem(holoBase, 1, False)
        endif
        if keycardBase != None && player != None && player.GetItemCount(keycardBase) == 0
            if allenAct != None && allenAct.GetItemCount(keycardBase) > 0
                allenAct.RemoveItem(keycardBase, allenAct.GetItemCount(keycardBase), True)
            endif
            player.AddItem(keycardBase, 1, False)
        endif
        NotifyGlowHolodiskRecovered()
        return
    endif

    ObjectReference auxGenObj = GetActiveAuxGenTerminal()
    if auxGenObj != None && akSender == auxGenObj
        NotifyWestTekZAXQuest(True)
        return
    endif

    if akSender == zaxObjRef
        NotifyWestTekZAXQuest(True)
        if !bWestTekPowerRestored
            Debug.Notification("[Supercomputadora ZAX 1.2] «Batería al 4%. Restaura el Generador Auxiliar del laboratorio norte para operar mi Consola Maestra.»")
            return
        endif
        if !bZAXUplinkAuthorized
            Debug.Notification("[Supercomputadora ZAX 1.2] «Energía al 100%. Inicia sesión primero en mi Consola Maestra contigua para autorizar el enlace de voz.»")
            return
        endif
        ForceAllGlowAliases()
        NotifyWestTekZAXQuest(True)
        zaxWaitTicks = 0
        bZAXSceneObservedPlaying = False
        StartTimer(1.2, 92)
        return
    endif

    ObjectReference vaultDoorAct = Game.GetFormFromFile(0x00002838, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference zaxSafeAct = GetActiveZAXVaultSafe()
    ObjectReference oldSafeAct = Game.GetFormFromFile(0x00002835, "Vault13Chronicles.esp") as ObjectReference
    if (vaultDoorAct != None && akSender == vaultDoorAct && vaultDoorAct.IsLocked()) || (zaxSafeAct != None && akSender == zaxSafeAct && zaxSafeAct.IsLocked()) || (oldSafeAct != None && akSender == oldSafeAct && oldSafeAct.IsLocked())
        NotifyWestTekZAXQuest(True)
        if !bWestTekPowerRestored
            Debug.Notification("[Cámara Acorazada de West Tek] Cerrada por seguridad. Restaura primero el Generador Auxiliar del laboratorio norte y opera la Consola Maestra de ZAX 1.2.")
        else
            Debug.Notification("[Cámara Acorazada de West Tek] Usa la Consola Maestra de ZAX 1.2 abajo (vence al ajedrez o anula la seguridad con la Tarjeta del Sgto. Allen / Ciencia).")
        endif
        return
    endif

    if akSender == sentryObjRef
        Debug.Notification("[Centinela ZAX-WT01] «Protocolo de Cuarentena West Tek. Acceso restringido al núcleo subterráneo (escotilla del cráter); recupere el Holodisco del Sargento Dennis Allen.»")
        if Self.GetStage() < 20 && !Self.IsCompleted() && !Self.IsStageDone(40) && !bRewardGranted
            Self.SetStage(20)
        endif
        ForceAllGlowAliases()
        if !Self.IsCompleted() && !Self.IsStageDone(40) && !bRewardGranted
            Self.SetActive(True)
        endif
        return
    endif

    int curStage = Self.GetStage()
    if Self.IsCompleted() || Self.IsStageDone(40) || bRewardGranted
        bRewardGranted = True
        curStage = 40
    endif
    bool playerHasHolo = (holoBase != None && player != None && player.GetItemCount(holoBase) > 0)
    if (akSender == talusRef || akSender == cabbotRef) && (curStage == 22 || curStage == 25 || (playerHasHolo && curStage < 40))
        NotifyGlowHolodiskRecovered()
        DeliverHolodiskToTalus()
        if akSender == cabbotRef || Self.GetStage() >= 30
            UnlockLostHillsBunkerForInitiate()
            if Self.GetStage() < 40
                Self.SetStage(40)
            endif
        endif
        ForceAllGlowAliases()
        SilenceGlowActorsExcept(akSender as Actor)
        RefreshGlowSettlementLayout()
        return
    endif

    ForceAllGlowAliases()
    RefreshGlowSettlementLayout()
    SilenceGlowActorsExcept(akSender as Actor)
    if akSender == cabbotRef && (curStage == 30 || (bItemDelivered && curStage < 40))
        UnlockLostHillsBunkerForInitiate()
        if Self.GetStage() < 40
            Self.SetStage(40)
        endif
    elseif akSender == cabbotRef && curStage < 25
        sceneWaitTicks = 0
        StartTimer(1.2, 91)
        StartTimer(2.0, 94)
    elseif akSender == talusRef && curStage < 20
        StartTimer(2.0, 94)
    endif
EndEvent

Function QueueJumpToGlow()
    if bMenuJumpBusy
        return
    endif
    bMenuJumpBusy = True
    SetupGlowListeners()
    StartTimer(0.6, 95)
EndFunction

Event OnTimer(int aiTimerID)
    if aiTimerID == 91
        Scene introScene = Game.GetFormFromFile(0x00013100, "Vault13Chronicles.esp") as Scene
        Actor cabbotActor = Game.GetFormFromFile(0x000035D0, "Vault13Chronicles.esp") as Actor
        if Self.IsRunning() && introScene != None && Self.GetStage() < 25
            if !introScene.IsPlaying() && !Utility.IsInMenuMode() && (cabbotActor == None || (!cabbotActor.IsInDialogueWithPlayer() && !cabbotActor.IsTalking()))
                ForceAllGlowAliases()
                SilenceGlowActorsExcept(cabbotActor)
                if Self.IsRunning()
                    introScene.Start()
                endif
            endif
        endif
    elseif aiTimerID == 92
        if !bWestTekPowerRestored || !bZAXUplinkAuthorized
            return
        endif
        Scene zaxScene = Game.GetFormFromFile(0x00013101, "Vault13Chronicles.esp") as Scene
        Actor zaxActor = Game.GetFormFromFile(0x00002815, "Vault13Chronicles.esp") as Actor
        if zaxScene != None
            if zaxScene.IsPlaying()
                bZAXSceneObservedPlaying = True
                StartTimer(1.5, 92)
            elseif bZAXSceneObservedPlaying
                bZAXSceneObservedPlaying = False
                bZAXConversed = True
                GrantZAXSterilityHolodisk()
                NotifyWestTekZAXQuest(True)
            elseif zaxActor != None && (zaxActor.IsTalking() || zaxActor.IsInDialogueWithPlayer()) && zaxWaitTicks < 15
                zaxWaitTicks += 1
                StartTimer(1.5, 92)
            elseif !Utility.IsInMenuMode()
                ForceAllGlowAliases()
                ForceQuestAlias(11, 0x00002815)
                bZAXSceneObservedPlaying = True
                zaxScene.Start()
                StartTimer(1.5, 92)
            elseif zaxWaitTicks < 15
                zaxWaitTicks += 1
                StartTimer(1.5, 92)
            endif
        endif
    elseif aiTimerID == 93
        if !bPendingLowPowerMsg && !bPendingVoiceStart && !bPendingChessMatch && pendingOverrideMsg == 0 && zaxPendingAction <= 0
            return
        endif
        Actor pSit = Game.GetPlayer()
        if Utility.IsInMenuMode() || (pSit != None && pSit.GetSitState() != 0)
            StartTimer(0.3, 93)
            return
        endif
        if bPendingLowPowerMsg
            bPendingLowPowerMsg = False
            NotifyWestTekZAXQuest(True)
            Message lowPwrMsg = Game.GetFormFromFile(0x000011CA, "Vault13Chronicles.esp") as Message
            if lowPwrMsg != None
                lowPwrMsg.Show(0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
            else
                Debug.MessageBox("ZAX 1.2 — ENERGÍA PRINCIPAL DESCONECTADA (4%)\n\nSe ha marcado en tu brújula la Consola del Generador Auxiliar en el laboratorio norte de West Tek.")
            endif
        endif
        if pendingOverrideMsg > 0
            int oMsg = pendingOverrideMsg
            pendingOverrideMsg = 0
            if oMsg == 1
                Debug.MessageBox("ZAX 1.2 — CÁMARA ACORAZADA EXPERIMENTAL\n\nLa compuerta de la Cámara Acorazada Experimental en la galería superior ya está desbloqueada y abierta.")
            elseif oMsg == 2
                Debug.MessageBox("ZAX 1.2 — ANULACIÓN DE SEGURIDAD COMPLETADA\n\nCredenciales verificadas (+300 XP). La compuerta de la Cámara Acorazada Experimental (galería acristalada superior) ya está abierta con el Prototipo de Rifle de Plasma YK42-WT y suministros experimentales.")
            else
                Debug.MessageBox("ZAX 1.2 — ANULACIÓN DENEGADA\n\nNo dispones de autorización suficiente. Recoge la Tarjeta de Seguridad de West Tek del cadáver del Sargento Dennis Allen (pasillo superior, junto al Holodisco de la Hermandad), o alcanza Inteligencia 7+ / ventaja Ciencia.")
            endif
        endif
        if bPendingVoiceStart
            bPendingVoiceStart = False
            ForceAllGlowAliases()
            ForceQuestAlias(11, 0x00002815)
            Debug.Notification("[ZAX 1.2] «Enlace neural de voz autorizado. Escucha mi informe sobre el Proyecto VEF y el Maestro.»")
            NotifyWestTekZAXQuest(True)
        endif
        if bPendingChessMatch
            bPendingChessMatch = False
            RunInteractiveZAXChessMatch()
        endif
        if zaxPendingAction > 0
            int zAct = zaxPendingAction
            zaxPendingAction = 0
            ProcessZAXPendingAction(zAct)
        endif
    elseif aiTimerID == 94
        if Self.GetStage() < 20
            Self.SetStage(20)
        endif
    elseif aiTimerID == 95
        bMenuJumpBusy = False
        Actor player = Game.GetPlayer()
        Form v13Suit = Game.GetFormFromFile(0x00001307, "Vault13Chronicles.esp")
        if v13Suit != None && player.GetItemCount(v13Suit) == 0
            player.AddItem(v13Suit, 1, True)
        endif
        Form colt6520 = Game.GetFormFromFile(0x00001102, "Vault13Chronicles.esp")
        if colt6520 != None && player.GetItemCount(colt6520) == 0
            player.AddItem(colt6520, 1, False)
        endif
        Form ammo10 = Game.GetFormFromFile(0x0001F276, "Fallout4.esm")
        if ammo10 != None && player.GetItemCount(ammo10) < 80
            player.AddItem(ammo10, 80, True)
        endif
        Form stimpak = Game.GetFormFromFile(0x00023736, "Fallout4.esm")
        if stimpak != None && player.GetItemCount(stimpak) < 6
            player.AddItem(stimpak, 6, True)
        endif
        ObjectReference lhMarker = Game.GetFormFromFile(0x00003418, "Vault13Chronicles.esp") as ObjectReference
        if lhMarker != None
            lhMarker.EnableNoWait()
            lhMarker.AddToMap(True)
        endif
        ObjectReference mapMarker = Game.GetFormFromFile(0x0000341F, "Vault13Chronicles.esp") as ObjectReference
        if mapMarker != None
            mapMarker.EnableNoWait()
            mapMarker.AddToMap(True)
        endif
        ObjectReference ftMarker = Game.GetFormFromFile(0x0000351F, "Vault13Chronicles.esp") as ObjectReference
        if ftMarker != None
            player.MoveTo(ftMarker)
            RefreshGlowSettlementLayout()
            StartTimer(1.0, 97)
            Debug.Notification("Trasladado al Puesto Exterior de Lost Hills (2161). Habla con Cabbot o el Paladín Talus para la prueba de El Resplandor.")
        endif
    elseif aiTimerID == 96
        SetupGlowListeners(True)
    elseif aiTimerID == 97
        RefreshGlowSettlementLayout()
    elseif aiTimerID == 98
        CheckWestTekRadiationLoop()
    elseif aiTimerID == 99
        ClearStuckWestTekRadiation(Game.GetPlayer())
    endif
EndEvent

Event OnStageSet(int auiStageID, int auiItemID)
    bool doStg20 = False
    bool doStg22 = False
    bool doStg25 = False
    bool doStg30 = False
    bool doReward40 = False
    if auiStageID == 20
        if !bStg20Notified
            bStg20Notified = True
            doStg20 = True
        endif
    elseif auiStageID == 22
        if !bStg22Notified
            bStg22Notified = True
            doStg22 = True
        endif
    elseif auiStageID == 25
        if !bStg25Notified
            bStg25Notified = True
            doStg25 = True
        endif
    elseif auiStageID == 30
        if !bStg30Notified
            bStg30Notified = True
            doStg30 = True
        endif
    elseif auiStageID == 40
        if !bRewardGranted
            bRewardGranted = True
            doReward40 = True
        endif
    endif

    SetupGlowListeners()
    Actor player = Game.GetPlayer()
    Form holoBase = Game.GetFormFromFile(0x00001454, "Vault13Chronicles.esp")

    if auiStageID == 11
        if Self.GetStage() < 20 && !Self.IsCompleted()
            ForceAllGlowAliases()
            if !IsObjectiveDisplayed(11)
                SetObjectiveDisplayed(11, True, False)
            endif
            Self.SetActive(True)
        endif
    elseif auiStageID == 20
        if IsObjectiveDisplayed(11)
            SetObjectiveCompleted(11, True)
            SetObjectiveDisplayed(11, False, False)
        endif
        ObjectReference mapMarker = Game.GetFormFromFile(0x0000341F, "Vault13Chronicles.esp") as ObjectReference
        if mapMarker != None
            mapMarker.EnableNoWait()
            if !mapMarker.IsMapMarkerVisible()
                mapMarker.AddToMap(False)
            endif
        endif
        if holoBase != None && player.GetItemCount(holoBase) > 0
            Self.SetStage(25)
            return
        endif
        ForceAllGlowAliases()
        if !IsObjectiveDisplayed(20)
            SetObjectiveDisplayed(20, True, False)
        endif
        Self.SetActive(True)
        if doStg20
            Debug.Notification("Misión Secundaria: El Resplandor (West Tek) — Adéntrate en el complejo subterráneo de West Tek y recupera el Holodisco del Sargento Dennis Allen.")
        endif
    elseif auiStageID == 22
        if IsObjectiveDisplayed(11)
            SetObjectiveCompleted(11, True)
            SetObjectiveDisplayed(11, False, False)
        endif
        if holoBase != None && player.GetItemCount(holoBase) > 0
            Self.SetStage(25)
            return
        endif
        ForceAllGlowAliases()
        SetObjectiveCompleted(20, True)
        if !IsObjectiveDisplayed(22)
            SetObjectiveDisplayed(22, True, False)
        endif
        Self.SetActive(True)
        if doStg22
            Debug.Notification("Desciende al interior del complejo West Tek y recupera el Holodisco del Sargento Dennis Allen.")
        endif
    elseif auiStageID == 25
        SetObjectiveCompleted(20, True)
        if IsObjectiveDisplayed(22)
            SetObjectiveCompleted(22, True)
        endif
        if !IsObjectiveDisplayed(25)
            SetObjectiveDisplayed(25, True, False)
        endif
        Self.SetActive(True)
        if doStg25
            Debug.Notification("Holodisco del Sargento Allen recuperado en West Tek. Entrégaselo al Paladín Talus en la entrada de Lost Hills.")
        endif
    elseif auiStageID == 30
        if !bItemDelivered
            DeliverHolodiskToTalus()
        endif
        UnlockLostHillsBunkerForInitiate()
        SetObjectiveCompleted(20, True)
        if IsObjectiveDisplayed(22)
            SetObjectiveCompleted(22, True)
        endif
        SetObjectiveCompleted(25, True)
        if !IsObjectiveDisplayed(30)
            SetObjectiveDisplayed(30, True, False)
        endif
        Self.SetActive(True)
        if doStg30
            Debug.Notification("¡El Paladín Talus ha autenticado el holodisco! El búnker de Lost Hills se ha abierto. Habla con Cabbot para tu recompensa.")
        endif
    elseif auiStageID == 40
        UnlockLostHillsBunkerForInitiate()
        SetObjectiveCompleted(20, True)
        if IsObjectiveDisplayed(22)
            SetObjectiveCompleted(22, True)
        endif
        SetObjectiveCompleted(25, True)
        SetObjectiveCompleted(30, True)
        if doReward40
            Form caps = Game.GetFormFromFile(0x0000000F, "Fallout4.esm")
            Form wattz2000 = Game.GetFormFromFile(0x00001108, "Vault13Chronicles.esp")
            Form cells = Game.GetFormFromFile(0x000C1897, "Fallout4.esm")
            Form radx = Game.GetFormFromFile(0x00024057, "Fallout4.esm")
            if caps != None
                player.AddItem(caps, 700, False)
            endif
            if wattz2000 != None && player.GetItemCount(wattz2000) == 0
                player.AddItem(wattz2000, 1, False)
            endif
            if cells != None
                player.AddItem(cells, 45, False)
            endif
            if radx != None
                player.AddItem(radx, 4, False)
            endif
            Game.RewardPlayerXP(450)
            Debug.Notification("¡Misión completada: La Prueba de El Resplandor! Acceso completo al búnker de Lost Hills, Rifle Láser Wattz 2000, +700 Chapas y +450 XP.")
        endif
        Self.CompleteAllObjectives()
        Self.CompleteQuest()
    endif
EndEvent
