Scriptname V13SideQuestJunktownSyndicateScript extends Quest

bool bGizmoResolved = False
bool bUrnRecovered = False
bool bUrnReturnedToNeal = False
bool bDocMorbidExposed = False
bool bFinalRewardGranted = False
bool bRewardGranted = False
bool bStg15Done = False
bool bStg20Done = False
bool bStg24Done = False
bool bStg28Done = False
bool bStg29Done = False
bool bStg30Done = False
int sceneWaitTicks = 0

Function ForceQuestAlias(int aiAliasID, int aiFormID)
    ObjectReference targetRef = Game.GetFormFromFile(aiFormID, "Vault13Chronicles.esp") as ObjectReference
    ReferenceAlias al = Self.GetAlias(aiAliasID) as ReferenceAlias
    if al != None && targetRef != None
        if al.GetReference() != targetRef
            al.ForceRefTo(targetRef)
        endif
    endif
EndFunction

Function ClearQuestAlias(int aiAliasID)
    ReferenceAlias al = Self.GetAlias(aiAliasID) as ReferenceAlias
    if al != None && al.GetReference() != None
        al.Clear()
    endif
EndFunction

Function SyncSyndicateProgressFlags()
    Actor player = Game.GetPlayer()
    Form tapeBase = Game.GetFormFromFile(0x0000145A, "Vault13Chronicles.esp")
    Form urnBase = Game.GetFormFromFile(0x0000145B, "Vault13Chronicles.esp")
    Actor gizmoAct = Game.GetFormFromFile(0x000035DE, "Vault13Chronicles.esp") as Actor
    Actor vinnieAct = Game.GetFormFromFile(0x000035EC, "Vault13Chronicles.esp") as Actor
    Quest killianQ = Game.GetFormFromFile(0x00010000, "Vault13Chronicles.esp") as Quest

    if player != None
        if tapeBase != None && player.GetItemCount(tapeBase) > 0
            bGizmoResolved = True
        endif
        if urnBase != None && player.GetItemCount(urnBase) > 0
            bUrnRecovered = True
        endif
    endif
    if bUrnReturnedToNeal || Self.IsStageDone(22) || Self.IsStageDone(23)
        bUrnRecovered = True
    endif
    if Self.IsStageDone(26) || Self.IsStageDone(27)
        bGizmoResolved = True
    endif
    if gizmoAct != None && gizmoAct.IsDead()
        bGizmoResolved = True
    endif
    if vinnieAct != None && vinnieAct.IsDead()
        bUrnRecovered = True
    endif
    if killianQ != None && (killianQ.IsCompleted() || killianQ.GetStage() >= 30 || killianQ.IsStageDone(30) || killianQ.IsStageDone(40)) && bUrnRecovered
        bGizmoResolved = True
    endif
    if Self.IsCompleted() || Self.GetStage() >= 40 || Self.IsStageDone(40) || Self.IsStageDone(30)
        bUrnRecovered = True
        bUrnReturnedToNeal = True
        bGizmoResolved = True
        bFinalRewardGranted = True
    endif
EndFunction

bool Function IsAnySyndicateScenePlaying()
    Scene gizmoS = Game.GetFormFromFile(0x00019100, "Vault13Chronicles.esp") as Scene
    Scene nealS = Game.GetFormFromFile(0x00019101, "Vault13Chronicles.esp") as Scene
    Scene vinnieS = Game.GetFormFromFile(0x00019102, "Vault13Chronicles.esp") as Scene
    Scene morbidS = Game.GetFormFromFile(0x00019103, "Vault13Chronicles.esp") as Scene
    if (gizmoS != None && gizmoS.IsPlaying()) || (nealS != None && nealS.IsPlaying()) || (vinnieS != None && vinnieS.IsPlaying()) || (morbidS != None && morbidS.IsPlaying())
        return True
    endif
    return False
EndFunction

Function TryClearGizmoAliasSafely()
    Scene gizmoScnS = Game.GetFormFromFile(0x00019100, "Vault13Chronicles.esp") as Scene
    if gizmoScnS != None && gizmoScnS.IsPlaying()
        StartTimer(1.2, 96)
        return
    endif
    ClearQuestAlias(1)
EndFunction

Function TryClearVinnieAliasSafely()
    Scene vinnieScnS = Game.GetFormFromFile(0x00019102, "Vault13Chronicles.esp") as Scene
    if vinnieScnS != None && vinnieScnS.IsPlaying()
        StartTimer(1.2, 96)
        return
    endif
    ClearQuestAlias(9)
EndFunction

Function DisableSyndicateAntagonistsSafely()
    if !bFinalRewardGranted || IsAnySyndicateScenePlaying()
        return
    endif
    Actor gizmoAct = Game.GetFormFromFile(0x000035DE, "Vault13Chronicles.esp") as Actor
    Actor izoAct = Game.GetFormFromFile(0x000035DF, "Vault13Chronicles.esp") as Actor
    Actor vinnieAct = Game.GetFormFromFile(0x000035EC, "Vault13Chronicles.esp") as Actor
    if gizmoAct != None && !gizmoAct.IsDead()
        gizmoAct.DisableNoWait()
    endif
    if izoAct != None && !izoAct.IsDead()
        izoAct.DisableNoWait()
    endif
    if vinnieAct != None && !vinnieAct.IsDead()
        vinnieAct.DisableNoWait()
    endif
EndFunction

Function FinalizeSyndicateQuestCleanly()
    SetObjectiveCompleted(15, True)
    SetObjectiveCompleted(20, True)
    SetObjectiveCompleted(21, True)
    SetObjectiveCompleted(22, True)
    if Self.IsObjectiveDisplayed(22)
        Self.SetObjectiveDisplayed(22, False, False)
    endif
    if Self.IsObjectiveDisplayed(30)
        SetObjectiveCompleted(30, True)
    endif
    Self.CompleteAllObjectives()
    if IsAnySyndicateScenePlaying()
        StartTimer(1.2, 96)
        return
    endif
    DisableSyndicateAntagonistsSafely()
    ClearQuestAlias(0)
    TryClearGizmoAliasSafely()
    TryClearVinnieAliasSafely()
    ClearQuestAlias(10)
    if !Self.IsCompleted()
        Self.CompleteQuest()
    endif
EndFunction

Function ForceAllSyndicateAliases()
    SyncSyndicateProgressFlags()
    if Self.IsCompleted() || Self.GetStage() >= 40 || Self.IsStageDone(40) || Self.IsStageDone(30) || (bFinalRewardGranted && bUrnReturnedToNeal)
        if Self.GetStage() < 40 && !Self.IsCompleted() && Self.IsRunning()
            Self.SetStage(40)
        endif
        FinalizeSyndicateQuestCleanly()
        return
    endif

    ForceQuestAlias(0, 0x000035DC)
    if !bGizmoResolved
        ForceQuestAlias(1, 0x000035DE)
    else
        if Self.IsObjectiveDisplayed(21)
            SetObjectiveCompleted(21, True)
            Self.SetObjectiveDisplayed(21, False, False)
        endif
        TryClearGizmoAliasSafely()
    endif
    ForceQuestAlias(2, 0x00003005)
    ForceQuestAlias(3, 0x00002003)
    ForceQuestAlias(4, 0x0000351C)
    ForceQuestAlias(5, 0x00002101)
    ForceQuestAlias(6, 0x00003501)
    ForceQuestAlias(7, 0x00002206)
    ForceQuestAlias(8, 0x00002035)
    if !bUrnRecovered
        ForceQuestAlias(9, 0x000035EC)
    else
        if Self.IsObjectiveDisplayed(20)
            SetObjectiveCompleted(20, True)
            Self.SetObjectiveDisplayed(20, False, False)
        endif
        TryClearVinnieAliasSafely()
    endif
    ForceQuestAlias(10, 0x000035DD)
EndFunction

Function StartJunktownSyndicateQuest()
    BindSyndicateListeners()
    if Self.GetStage() < 15
        Self.SetStage(15)
    endif
EndFunction

Function CheckLarsSyndicateReward()
    SyncSyndicateProgressFlags()
    if bGizmoResolved
        SetObjectiveCompleted(21, True)
        if Self.IsObjectiveDisplayed(21)
            Self.SetObjectiveDisplayed(21, False, False)
        endif
        TryClearGizmoAliasSafely()
        if bUrnRecovered && !bFinalRewardGranted
            if !bUrnReturnedToNeal
                DeliverUrnToNeal()
            endif
            GrantSyndicateFinalReward()
        endif
    endif
EndFunction

Function StopAllSyndicateScenesExcept(int aiKeepSceneIdx)
    Scene gizmoScn = Game.GetFormFromFile(0x00019100, "Vault13Chronicles.esp") as Scene
    Scene nealScn = Game.GetFormFromFile(0x00019101, "Vault13Chronicles.esp") as Scene
    Scene vinnieScn = Game.GetFormFromFile(0x00019102, "Vault13Chronicles.esp") as Scene
    Scene morbidScn = Game.GetFormFromFile(0x00019103, "Vault13Chronicles.esp") as Scene
    if aiKeepSceneIdx != 1 && gizmoScn != None && gizmoScn.IsPlaying()
        gizmoScn.Stop()
    endif
    if aiKeepSceneIdx != 2 && nealScn != None && nealScn.IsPlaying()
        nealScn.Stop()
    endif
    if aiKeepSceneIdx != 3 && vinnieScn != None && vinnieScn.IsPlaying()
        vinnieScn.Stop()
    endif
    if aiKeepSceneIdx != 4 && morbidScn != None && morbidScn.IsPlaying()
        morbidScn.Stop()
    endif

    ; Cross-quest silence for Junktown base quest scenes when speaker is idle
    Scene sKil = Game.GetFormFromFile(0x00010100, "Vault13Chronicles.esp") as Scene
    Scene sLar = Game.GetFormFromFile(0x00010101, "Vault13Chronicles.esp") as Scene
    Scene sTyc = Game.GetFormFromFile(0x00010102, "Vault13Chronicles.esp") as Scene
    Scene sKen = Game.GetFormFromFile(0x000D7200, "Vault13Chronicles.esp") as Scene
    Actor aKil = Game.GetFormFromFile(0x000035C0, "Vault13Chronicles.esp") as Actor
    Actor aLar = Game.GetFormFromFile(0x000035C1, "Vault13Chronicles.esp") as Actor
    Actor aTyc = Game.GetFormFromFile(0x000035C2, "Vault13Chronicles.esp") as Actor
    Actor aKen = Game.GetFormFromFile(0x000035C4, "Vault13Chronicles.esp") as Actor
    if sKil != None && sKil.IsPlaying() && (aKil == None || (!aKil.IsInDialogueWithPlayer() && !aKil.IsTalking()))
        sKil.Stop()
    endif
    if sLar != None && sLar.IsPlaying() && (aLar == None || (!aLar.IsInDialogueWithPlayer() && !aLar.IsTalking()))
        sLar.Stop()
    endif
    if sTyc != None && sTyc.IsPlaying() && (aTyc == None || (!aTyc.IsInDialogueWithPlayer() && !aTyc.IsTalking()))
        sTyc.Stop()
    endif
    if sKen != None && sKen.IsPlaying() && (aKen == None || (!aKen.IsInDialogueWithPlayer() && !aKen.IsTalking()))
        sKen.Stop()
    endif
EndFunction

Function EquipSyndicateActorGear(Actor akAct, int aiOutfitID, int aiBodyArmorID, int aiHatID, int aiOldBodyID)
    if akAct == None || akAct.IsDead() || !akAct.Is3DLoaded() || akAct.IsTalking() || akAct.IsInDialogueWithPlayer()
        return
    endif
    Actor plDist = Game.GetPlayer()
    if plDist != None && akAct.GetDistance(plDist) < 2200.0
        return
    endif
    Form bodyArmor = None
    if aiBodyArmorID > 0
        bodyArmor = Game.GetFormFromFile(aiBodyArmorID, "Fallout4.esm")
    endif
    Outfit otft = Game.GetFormFromFile(aiOutfitID, "Vault13Chronicles.esp") as Outfit
    if otft != None && (bodyArmor == None || !akAct.IsEquipped(bodyArmor))
        akAct.SetOutfit(otft, false)
    endif
    if aiOldBodyID > 0
        Form oldBody = Game.GetFormFromFile(aiOldBodyID, "Fallout4.esm")
        if oldBody != None && akAct.GetItemCount(oldBody) > 0
            akAct.RemoveItem(oldBody, akAct.GetItemCount(oldBody), true, None)
        endif
    endif
    if bodyArmor != None && !akAct.IsEquipped(bodyArmor)
        if akAct.GetItemCount(bodyArmor) == 0
            akAct.AddItem(bodyArmor, 1, true)
        endif
        akAct.EquipItem(bodyArmor, false, true)
    endif
    if aiHatID > 0
        Form hatForm = Game.GetFormFromFile(aiHatID, "Fallout4.esm")
        if hatForm != None && !akAct.IsEquipped(hatForm)
            if akAct.GetItemCount(hatForm) == 0
                akAct.AddItem(hatForm, 1, true)
            endif
            akAct.EquipItem(hatForm, false, true)
        endif
    endif
EndFunction

Function RefreshJunktownSyndicateLayout()
    Actor pJSyn = Game.GetPlayer()
    WorldSpace caliJSyn = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if pJSyn == None || caliJSyn == None || pJSyn.GetWorldSpace() != caliJSyn
        return
    endif
    ObjectReference junkFTSyn = Game.GetFormFromFile(0x0000351C, "Vault13Chronicles.esp") as ObjectReference
    if junkFTSyn != None
        if Math.Abs(junkFTSyn.GetPositionX() - 7500.0) > 10.0 || Math.Abs(junkFTSyn.GetPositionY() - 5500.0) > 10.0 || Math.Abs(junkFTSyn.GetPositionZ() - 80.0) > 10.0
            junkFTSyn.SetPosition(7500.0, 5500.0, 80.0)
        endif
    endif
    Actor nealAct = Game.GetFormFromFile(0x000035DC, "Vault13Chronicles.esp") as Actor
    if nealAct != None && !nealAct.IsDead()
        if nealAct.IsDisabled()
            nealAct.EnableNoWait()
        endif
        if nealAct.Is3DLoaded() && !nealAct.IsInCombat() && !nealAct.IsTalking() && !nealAct.IsInDialogueWithPlayer()
            nealAct.AllowPCDialogue(True)
            nealAct.BlockActivation(False, False)
            if Math.Abs(nealAct.GetPositionX() - 8040.0) > 350.0 || Math.Abs(nealAct.GetPositionY() - 7860.0) > 350.0 || Math.Abs(nealAct.GetPositionZ() - 86.5) > 18.0
                if junkFTSyn != None
                    nealAct.MoveTo(junkFTSyn, 540.0, 2360.0, 6.5, false)
                else
                    nealAct.SetPosition(8040.0, 7860.0, 86.5)
                endif
                nealAct.SetAngle(0.0, 0.0, 270.0)
                nealAct.EvaluatePackage(True)
            endif
            EquipSyndicateActorGear(nealAct, 0x00001031, 0x00237685, 0, 0x000A740B)
        endif
    endif

    Actor morbidAct = Game.GetFormFromFile(0x000035DD, "Vault13Chronicles.esp") as Actor
    if morbidAct != None && !morbidAct.IsDead()
        if morbidAct.IsDisabled()
            morbidAct.EnableNoWait()
        endif
        if morbidAct.Is3DLoaded() && !morbidAct.IsInCombat() && !morbidAct.IsTalking() && !morbidAct.IsInDialogueWithPlayer()
            morbidAct.AllowPCDialogue(True)
            morbidAct.BlockActivation(False, False)
            if Math.Abs(morbidAct.GetPositionX() - 9150.0) > 450.0 || Math.Abs(morbidAct.GetPositionY() - 3650.0) > 450.0 || Math.Abs(morbidAct.GetPositionZ() - 80.0) > 18.0
                if junkFTSyn != None
                    morbidAct.MoveTo(junkFTSyn, 1650.0, -1850.0, 0.0, false)
                else
                    morbidAct.SetPosition(9150.0, 3650.0, 80.0)
                endif
                morbidAct.SetAngle(0.0, 0.0, 315.0)
                morbidAct.EvaluatePackage(True)
            endif
            EquipSyndicateActorGear(morbidAct, 0x00001032, 0x001E8CAB, 0, 0x00178B68)
        endif
    endif

    ObjectReference coolerRef = Game.GetFormFromFile(0x000035E5, "Vault13Chronicles.esp") as ObjectReference
    if coolerRef != None
        if coolerRef.IsDisabled()
            coolerRef.EnableNoWait()
        endif
        if Math.Abs(coolerRef.GetPositionX() - 9360.0) > 60.0 || Math.Abs(coolerRef.GetPositionY() - 3720.0) > 60.0
            coolerRef.SetPosition(9360.0, 3720.0, 80.0)
        endif
    endif

    Actor gizmoAct = Game.GetFormFromFile(0x000035DE, "Vault13Chronicles.esp") as Actor
    Form tapeBase = Game.GetFormFromFile(0x0000145A, "Vault13Chronicles.esp")
    Form dossierBase = Game.GetFormFromFile(0x00001C83, "Vault13Chronicles.esp")
    ActorValue aggAV = Game.GetFormFromFile(0x000002BC, "Fallout4.esm") as ActorValue
    ActorValue confAV = Game.GetFormFromFile(0x000002BD, "Fallout4.esm") as ActorValue
    ActorValue asstAV = Game.GetFormFromFile(0x000002BF, "Fallout4.esm") as ActorValue
    Faction raiderFact = Game.GetFormFromFile(0x0001CBED, "Fallout4.esm") as Faction
    Actor player = Game.GetPlayer()
    if gizmoAct != None
        if gizmoAct.IsDisabled() && Self.GetStage() < 40 && !bFinalRewardGranted
            gizmoAct.EnableNoWait()
        endif
        if !gizmoAct.IsDead() && gizmoAct.Is3DLoaded() && !gizmoAct.IsTalking() && !gizmoAct.IsInDialogueWithPlayer()
            if confAV != None
                gizmoAct.SetValue(confAV, 4.0)
            endif
            if !bStg28Done && !bGizmoResolved
                if asstAV != None
                    gizmoAct.SetValue(asstAV, 0.0)
                endif
                if raiderFact != None && gizmoAct.IsInFaction(raiderFact)
                    gizmoAct.RemoveFromFaction(raiderFact)
                endif
                if aggAV != None
                    gizmoAct.SetValue(aggAV, 0.0)
                endif
                if gizmoAct.IsInCombat()
                    gizmoAct.StopCombat()
                    gizmoAct.StopCombatAlarm()
                endif
            endif
            if !gizmoAct.IsInCombat()
                gizmoAct.AllowPCDialogue(True)
                gizmoAct.BlockActivation(False, False)
                if Math.Abs(gizmoAct.GetPositionX() + 4160.0) > 450.0 || Math.Abs(gizmoAct.GetPositionY() - 2260.0) > 450.0
                    gizmoAct.SetPosition(-4160.0, 2260.0, 86.0)
                    gizmoAct.SetAngle(0.0, 0.0, 180.0)
                endif
                EquipSyndicateActorGear(gizmoAct, 0x0000102E, 0x001BDE07, 0x001BA8DA, 0x001536F4)
                if !bGizmoResolved && tapeBase != None && player != None && player.GetItemCount(tapeBase) == 0 && gizmoAct.GetItemCount(tapeBase) == 0
                    gizmoAct.AddItem(tapeBase, 1, True)
                endif
                if dossierBase != None && gizmoAct.GetItemCount(dossierBase) == 0
                    gizmoAct.AddItem(dossierBase, 1, True)
                endif
            endif
        endif
    endif

    Actor izoAct = Game.GetFormFromFile(0x000035DF, "Vault13Chronicles.esp") as Actor
    if izoAct != None && !izoAct.IsDead()
        if izoAct.IsDisabled() && Self.GetStage() < 40 && !bFinalRewardGranted
            izoAct.EnableNoWait()
        endif
        if izoAct.Is3DLoaded()
            if confAV != None
                izoAct.SetValue(confAV, 4.0)
            endif
            if !bStg28Done && !bGizmoResolved
                if asstAV != None
                    izoAct.SetValue(asstAV, 0.0)
                endif
                if raiderFact != None && izoAct.IsInFaction(raiderFact)
                    izoAct.RemoveFromFaction(raiderFact)
                endif
                if aggAV != None
                    izoAct.SetValue(aggAV, 0.0)
                endif
                if izoAct.IsInCombat()
                    izoAct.StopCombat()
                    izoAct.StopCombatAlarm()
                endif
            endif
            if !izoAct.IsInCombat()
                izoAct.BlockActivation(False, False)
                if Math.Abs(izoAct.GetPositionX() + 4300.0) > 450.0 || Math.Abs(izoAct.GetPositionY() - 2260.0) > 450.0
                    izoAct.SetPosition(-4300.0, 2260.0, 86.0)
                    izoAct.SetAngle(0.0, 0.0, 180.0)
                endif
                EquipSyndicateActorGear(izoAct, 0x0000102F, 0x00237679, 0x001C4BE8, 0x000B2D8E)
            endif
        endif
    endif

    Actor vinnieAct = Game.GetFormFromFile(0x000035EC, "Vault13Chronicles.esp") as Actor
    Form urnBase = Game.GetFormFromFile(0x0000145B, "Vault13Chronicles.esp")
    if vinnieAct != None
        if vinnieAct.IsDisabled() && Self.GetStage() < 40 && !bFinalRewardGranted
            vinnieAct.EnableNoWait()
        endif
        if !vinnieAct.IsDead() && vinnieAct.Is3DLoaded()
            if confAV != None
                vinnieAct.SetValue(confAV, 4.0)
            endif
            if !bStg24Done
                if asstAV != None
                    vinnieAct.SetValue(asstAV, 0.0)
                endif
                if raiderFact != None && vinnieAct.IsInFaction(raiderFact)
                    vinnieAct.RemoveFromFaction(raiderFact)
                endif
                if aggAV != None
                    vinnieAct.SetValue(aggAV, 0.0)
                endif
                if vinnieAct.IsInCombat()
                    vinnieAct.StopCombat()
                    vinnieAct.StopCombatAlarm()
                endif
            endif
            if !vinnieAct.IsInCombat()
                vinnieAct.AllowPCDialogue(True)
                vinnieAct.BlockActivation(False, False)
                if Math.Abs(vinnieAct.GetPositionX() + 2880.0) > 350.0 || Math.Abs(vinnieAct.GetPositionY() - 1580.0) > 350.0
                    vinnieAct.SetPosition(-2880.0, 1580.0, 86.0)
                    vinnieAct.SetAngle(0.0, 0.0, 270.0)
                endif
                EquipSyndicateActorGear(vinnieAct, 0x00001030, 0x00237682, 0x0017E91D, 0x000B2D8E)
                if !bUrnRecovered && urnBase != None && player != None && player.GetItemCount(urnBase) == 0 && vinnieAct.GetItemCount(urnBase) == 0
                    vinnieAct.AddItem(urnBase, 1, True)
                endif
            endif
        endif
    endif
EndFunction

Function BindSyndicateListeners(bool abRefreshLayout = True)
    Actor player = Game.GetPlayer()
    Form tapeBase = Game.GetFormFromFile(0x0000145A, "Vault13Chronicles.esp")
    Form urnBase = Game.GetFormFromFile(0x0000145B, "Vault13Chronicles.esp")
    Form ledgerBase = Game.GetFormFromFile(0x0000145C, "Vault13Chronicles.esp")
    Self.RemoveAllInventoryEventFilters()
    if tapeBase != None
        Self.AddInventoryEventFilter(tapeBase)
    endif
    if urnBase != None
        Self.AddInventoryEventFilter(urnBase)
    endif
    if ledgerBase != None
        Self.AddInventoryEventFilter(ledgerBase)
    endif
    if player != None
        RegisterForRemoteEvent(player, "OnPlayerLoadGame")
        RegisterForRemoteEvent(player, "OnLocationChange")
        if tapeBase != None || urnBase != None || ledgerBase != None
            RegisterForRemoteEvent(player as ObjectReference, "OnItemAdded")
        endif
    endif

    ForceAllSyndicateAliases()
    if abRefreshLayout
        RefreshJunktownSyndicateLayout()
    endif

    ObjectReference nealRef = Game.GetFormFromFile(0x000035DC, "Vault13Chronicles.esp") as ObjectReference
    if nealRef != None
        RegisterForRemoteEvent(nealRef, "OnActivate")
    endif
    ObjectReference morbidRef = Game.GetFormFromFile(0x000035DD, "Vault13Chronicles.esp") as ObjectReference
    if morbidRef != None
        RegisterForRemoteEvent(morbidRef, "OnActivate")
    endif
    ObjectReference coolerRef = Game.GetFormFromFile(0x000035E5, "Vault13Chronicles.esp") as ObjectReference
    if coolerRef != None
        RegisterForRemoteEvent(coolerRef, "OnActivate")
    endif
    Actor gizmoAct = Game.GetFormFromFile(0x000035DE, "Vault13Chronicles.esp") as Actor
    if gizmoAct != None
        RegisterForRemoteEvent(gizmoAct as ObjectReference, "OnActivate")
        if tapeBase != None
            RegisterForRemoteEvent(gizmoAct as ObjectReference, "OnItemRemoved")
        endif
        RegisterForRemoteEvent(gizmoAct, "OnDeath")
        if player != None && !gizmoAct.IsDead()
            RegisterForHitEvent(gizmoAct, player, None, None, -1, -1, -1, -1, True)
        endif
    endif
    Actor izoAct = Game.GetFormFromFile(0x000035DF, "Vault13Chronicles.esp") as Actor
    if izoAct != None
        RegisterForRemoteEvent(izoAct as ObjectReference, "OnActivate")
        RegisterForRemoteEvent(izoAct, "OnDeath")
        if player != None && !izoAct.IsDead()
            RegisterForHitEvent(izoAct, player, None, None, -1, -1, -1, -1, True)
        endif
    endif
    Actor vinnieAct = Game.GetFormFromFile(0x000035EC, "Vault13Chronicles.esp") as Actor
    if vinnieAct != None
        RegisterForRemoteEvent(vinnieAct as ObjectReference, "OnActivate")
        if urnBase != None
            RegisterForRemoteEvent(vinnieAct as ObjectReference, "OnItemRemoved")
        endif
        RegisterForRemoteEvent(vinnieAct, "OnDeath")
        if player != None && !vinnieAct.IsDead()
            RegisterForHitEvent(vinnieAct, player, None, None, -1, -1, -1, -1, True)
        endif
    endif
    WorldSpace v13Wrld = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if abRefreshLayout && player != None && v13Wrld != None && player.GetWorldSpace() == v13Wrld && Self.GetStage() < 40 && !Self.IsCompleted()
        StartTimer(1.5, 95)
    endif
EndFunction

Function CheckAdvanceToStage30()
    SyncSyndicateProgressFlags()
    if bUrnRecovered
        SetObjectiveCompleted(20, True)
        if Self.IsObjectiveDisplayed(20)
            Self.SetObjectiveDisplayed(20, False, False)
        endif
        TryClearVinnieAliasSafely()
    elseif Self.GetStage() >= 20 && Self.GetStage() < 40 && !Self.IsObjectiveDisplayed(20)
        ForceQuestAlias(9, 0x000035EC)
        Self.SetObjectiveDisplayed(20, True, False)
    endif

    if bGizmoResolved
        SetObjectiveCompleted(21, True)
        if Self.IsObjectiveDisplayed(21)
            Self.SetObjectiveDisplayed(21, False, False)
        endif
        TryClearGizmoAliasSafely()
    elseif Self.GetStage() >= 20 && Self.GetStage() < 40 && !Self.IsObjectiveDisplayed(21)
        ForceQuestAlias(1, 0x000035DE)
        Self.SetObjectiveDisplayed(21, True, False)
    endif

    if bGizmoResolved && bUrnRecovered
        SetObjectiveCompleted(22, True)
        if Self.IsObjectiveDisplayed(22)
            Self.SetObjectiveDisplayed(22, False, False)
        endif
        if bUrnReturnedToNeal && bFinalRewardGranted
            if Self.GetStage() < 40
                Self.SetStage(40)
            endif
            FinalizeSyndicateQuestCleanly()
        elseif Self.GetStage() < 30
            Self.SetStage(30)
        endif
    elseif bUrnRecovered && !bUrnReturnedToNeal
        ForceQuestAlias(0, 0x000035DC)
        if Self.GetStage() < 29
            Self.SetStage(29)
        elseif !Self.IsObjectiveDisplayed(22)
            Self.SetObjectiveDisplayed(22, True, False)
            Self.SetActive(True)
        endif
    elseif bUrnReturnedToNeal
        SetObjectiveCompleted(22, True)
        if Self.IsObjectiveDisplayed(22)
            Self.SetObjectiveDisplayed(22, False, False)
        endif
    endif
EndFunction

Function NotifyGizmoTapeRecovered()
    if bGizmoResolved
        CheckAdvanceToStage30()
        return
    endif
    bGizmoResolved = True
    Actor player = Game.GetPlayer()
    Actor gizmoAct = Game.GetFormFromFile(0x000035DE, "Vault13Chronicles.esp") as Actor
    Form tapeBase = Game.GetFormFromFile(0x0000145A, "Vault13Chronicles.esp")
    Form dossierBase = Game.GetFormFromFile(0x00001C83, "Vault13Chronicles.esp")
    if gizmoAct != None && tapeBase != None && gizmoAct.GetItemCount(tapeBase) > 0
        gizmoAct.RemoveItem(tapeBase, gizmoAct.GetItemCount(tapeBase), True)
    endif
    if gizmoAct != None && dossierBase != None && gizmoAct.GetItemCount(dossierBase) > 0
        gizmoAct.RemoveItem(dossierBase, gizmoAct.GetItemCount(dossierBase), True)
    endif
    if player != None
        if tapeBase != None && player.GetItemCount(tapeBase) == 0
            player.AddItem(tapeBase, 1, False)
        endif
        if dossierBase != None && player.GetItemCount(dossierBase) == 0
            player.AddItem(dossierBase, 1, True)
        endif
    endif
    Game.RewardPlayerXP(250)
    Debug.Notification("¡Has obtenido la Confesión Grabada de Gizmo! Devuélvesela al barman Neal en La Espumadera (Junktown).")
    CheckAdvanceToStage30()
EndFunction

Function NotifyNealUrnRecovered()
    if bUrnRecovered
        CheckAdvanceToStage30()
        return
    endif
    bUrnRecovered = True
    if Self.GetStage() < 20
        Self.SetStage(20)
    endif
    Actor player = Game.GetPlayer()
    Actor vinnieAct = Game.GetFormFromFile(0x000035EC, "Vault13Chronicles.esp") as Actor
    Form urnBase = Game.GetFormFromFile(0x0000145B, "Vault13Chronicles.esp")
    if vinnieAct != None && urnBase != None && vinnieAct.GetItemCount(urnBase) > 0
        vinnieAct.RemoveItem(urnBase, vinnieAct.GetItemCount(urnBase), True)
    endif
    if player != None && urnBase != None && player.GetItemCount(urnBase) == 0
        player.AddItem(urnBase, 1, False)
    endif
    Game.RewardPlayerXP(200)
    Debug.Notification("¡Has recuperado la Urna Funeraria de la esposa de Neal! Devuélvesela al barman Neal en La Espumadera.")
    CheckAdvanceToStage30()
EndFunction

Function NotifyDocMorbidLedgerRecovered()
    if bDocMorbidExposed
        return
    endif
    bDocMorbidExposed = True
    Actor player = Game.GetPlayer()
    ObjectReference coolerRef = Game.GetFormFromFile(0x000035E5, "Vault13Chronicles.esp") as ObjectReference
    Form ledgerBase = Game.GetFormFromFile(0x0000145C, "Vault13Chronicles.esp")
    Form docBook = Game.GetFormFromFile(0x00001C84, "Vault13Chronicles.esp")
    if coolerRef != None && ledgerBase != None && coolerRef.GetItemCount(ledgerBase) > 0
        coolerRef.RemoveItem(ledgerBase, coolerRef.GetItemCount(ledgerBase), True)
    endif
    if coolerRef != None && docBook != None && coolerRef.GetItemCount(docBook) > 0
        coolerRef.RemoveItem(docBook, coolerRef.GetItemCount(docBook), True)
    endif
    Form caps = Game.GetFormFromFile(0x0000000F, "Fallout4.esm")
    Form stim = Game.GetFormFromFile(0x00023736, "Fallout4.esm")
    Form radaway = Game.GetFormFromFile(0x00023742, "Fallout4.esm")
    if player != None
        if ledgerBase != None && player.GetItemCount(ledgerBase) == 0
            player.AddItem(ledgerBase, 1, False)
        endif
        if docBook != None && player.GetItemCount(docBook) == 0
            player.AddItem(docBook, 1, True)
        endif
        if caps != None
            player.AddItem(caps, 250, False)
        endif
        if stim != None
            player.AddItem(stim, 4, False)
        endif
        if radaway != None
            player.AddItem(radaway, 4, False)
        endif
        player.ResetHealthAndLimbs()
    endif
    Game.RewardPlayerXP(200)
    Debug.Notification("¡Has descubierto el secreto de Doc Morbid y sus envíos de «carne especial» a Iguana Bob en El Eje! (+250 chapas y suministros médicos)")
EndFunction

Function DeliverUrnToNeal()
    if bUrnReturnedToNeal
        return
    endif
    bUrnReturnedToNeal = True
    bUrnRecovered = True
    SetObjectiveCompleted(20, True)
    if Self.IsObjectiveDisplayed(20)
        Self.SetObjectiveDisplayed(20, False, False)
    endif
    SetObjectiveCompleted(22, True)
    if Self.IsObjectiveDisplayed(22)
        Self.SetObjectiveDisplayed(22, False, False)
    endif
    TryClearVinnieAliasSafely()
    Actor player = Game.GetPlayer()
    Form urnBase = Game.GetFormFromFile(0x0000145B, "Vault13Chronicles.esp")
    Form caps = Game.GetFormFromFile(0x0000000F, "Fallout4.esm")
    Form nukaQ = Game.GetFormFromFile(0x0004835F, "Fallout4.esm")
    Form stim = Game.GetFormFromFile(0x00023736, "Fallout4.esm")
    if player != None
        if urnBase != None && player.GetItemCount(urnBase) > 0
            player.RemoveItem(urnBase, 1, True)
        endif
        if caps != None
            player.AddItem(caps, 350, False)
        endif
        if nukaQ != None
            player.AddItem(nukaQ, 2, False)
        endif
        if stim != None
            player.AddItem(stim, 3, False)
        endif
    endif
    Game.RewardPlayerXP(250)
    Debug.Notification("Neal: «¡Me has devuelto la urna de mi esposa y has frenado a Vinnie! Toma 350 chapas y la mejor reserva de La Espumadera.»")
    SyncSyndicateProgressFlags()
    if bGizmoResolved
        GrantSyndicateFinalReward()
    endif
EndFunction

Function GrantSyndicateFinalReward()
    if bFinalRewardGranted
        if Self.GetStage() < 40
            Self.SetStage(40)
        endif
        FinalizeSyndicateQuestCleanly()
        return
    endif
    bFinalRewardGranted = True
    bRewardGranted = True
    Actor player = Game.GetPlayer()
    Form tapeBase = Game.GetFormFromFile(0x0000145A, "Vault13Chronicles.esp")
    Form caps = Game.GetFormFromFile(0x0000000F, "Fallout4.esm")
    Form stim = Game.GetFormFromFile(0x00023736, "Fallout4.esm")
    Form shells = Game.GetFormFromFile(0x0001F673, "Fallout4.esm")
    Form ammo10 = Game.GetFormFromFile(0x0001F276, "Fallout4.esm")
    if player != None
        if tapeBase != None && player.GetItemCount(tapeBase) > 0
            player.RemoveItem(tapeBase, 1, True)
        endif
        if caps != None
            player.AddItem(caps, 600, False)
        endif
        if stim != None
            player.AddItem(stim, 5, False)
        endif
        if shells != None
            player.AddItem(shells, 36, False)
        endif
        if ammo10 != None
            player.AddItem(ammo10, 60, False)
        endif
    endif
    if IsAnySyndicateScenePlaying()
        sceneWaitTicks = 0
        StartTimer(1.2, 97)
    else
        DisableSyndicateAntagonistsSafely()
    endif
    Game.RewardPlayerXP(450)
    Debug.Notification("¡El sindicato de Gizmo y la banda de Los Cráneos han caído! La guardia de Lars y Neal te entregan 600 chapas y munición.")
    if Self.GetStage() < 40
        Self.SetStage(40)
    endif
    FinalizeSyndicateQuestCleanly()
EndFunction

Event OnStageSet(int auiStageID, int auiItemID)
    if auiStageID == 15
        if bStg15Done
            return
        endif
        bStg15Done = True
    elseif auiStageID == 20
        if bStg20Done
            return
        endif
        bStg20Done = True
    elseif auiStageID == 24
        if bStg24Done
            return
        endif
        bStg24Done = True
    elseif auiStageID == 28
        if bStg28Done
            return
        endif
        bStg28Done = True
    elseif auiStageID == 29
        if bStg29Done
            return
        endif
        bStg29Done = True
    elseif auiStageID == 30
        if bStg30Done
            return
        endif
        bStg30Done = True
    elseif auiStageID == 40
        if bRewardGranted && bFinalRewardGranted
            FinalizeSyndicateQuestCleanly()
            return
        endif
        bRewardGranted = True
    endif

    BindSyndicateListeners()

    if auiStageID == 15
        ForceQuestAlias(0, 0x000035DC)
        if !Self.IsObjectiveDisplayed(15)
            Self.SetObjectiveDisplayed(15, True, False)
            Self.SetActive(True)
        endif
    elseif auiStageID == 20
        ForceAllSyndicateAliases()
        SetObjectiveCompleted(15, True)
        if Self.IsObjectiveDisplayed(15)
            Self.SetObjectiveDisplayed(15, False, False)
        endif
        bool bNeedTrack20 = False
        if !bUrnRecovered && !Self.IsObjectiveDisplayed(20)
            Self.SetObjectiveDisplayed(20, True, False)
            bNeedTrack20 = True
        endif
        if !bGizmoResolved && !Self.IsObjectiveDisplayed(21)
            Self.SetObjectiveDisplayed(21, True, False)
            bNeedTrack20 = True
        endif
        if bNeedTrack20
            Quest killianQ20 = Game.GetFormFromFile(0x00010000, "Vault13Chronicles.esp") as Quest
            if killianQ20 == None || killianQ20.GetStage() != 30
                Self.SetActive(True)
            endif
        endif
        CheckAdvanceToStage30()
    elseif auiStageID == 22 || auiStageID == 23
        sceneWaitTicks = 0
        StartTimer(1.2, 97)
        NotifyNealUrnRecovered()
    elseif auiStageID == 24
        StopAllSyndicateScenesExcept(0)
        Actor player = Game.GetPlayer()
        Actor vinnieAct = Game.GetFormFromFile(0x000035EC, "Vault13Chronicles.esp") as Actor
        Faction playerFactV = Game.GetFormFromFile(0x0001C21C, "Fallout4.esm") as Faction
        Faction raiderFact = Game.GetFormFromFile(0x0001CBED, "Fallout4.esm") as Faction
        ActorValue aggAV = Game.GetFormFromFile(0x000002BC, "Fallout4.esm") as ActorValue
        ActorValue confAV = Game.GetFormFromFile(0x000002BD, "Fallout4.esm") as ActorValue
        ActorValue asstAV = Game.GetFormFromFile(0x000002BF, "Fallout4.esm") as ActorValue
        if vinnieAct != None && !vinnieAct.IsDead() && player != None && !player.IsDead()
            if playerFactV != None && vinnieAct.IsInFaction(playerFactV)
                vinnieAct.RemoveFromFaction(playerFactV)
            endif
            if raiderFact != None && !vinnieAct.IsInFaction(raiderFact)
                vinnieAct.AddToFaction(raiderFact)
            endif
            if confAV != None
                vinnieAct.SetValue(confAV, 4.0)
            endif
            if asstAV != None
                vinnieAct.SetValue(asstAV, 2.0)
            endif
            if aggAV != None
                vinnieAct.SetValue(aggAV, 1.0)
            endif
            vinnieAct.EvaluatePackage()
            vinnieAct.StartCombat(player)
        endif
    elseif auiStageID == 25
        sceneWaitTicks = 0
        StartTimer(1.2, 97)
        NotifyDocMorbidLedgerRecovered()
    elseif auiStageID == 26 || auiStageID == 27
        sceneWaitTicks = 0
        StartTimer(1.2, 97)
        NotifyGizmoTapeRecovered()
    elseif auiStageID == 28
        StopAllSyndicateScenesExcept(0)
        Actor player = Game.GetPlayer()
        Actor gizmoAct = Game.GetFormFromFile(0x000035DE, "Vault13Chronicles.esp") as Actor
        Actor izoAct = Game.GetFormFromFile(0x000035DF, "Vault13Chronicles.esp") as Actor
        Faction playerFactG = Game.GetFormFromFile(0x0001C21C, "Fallout4.esm") as Faction
        Faction raiderFact = Game.GetFormFromFile(0x0001CBED, "Fallout4.esm") as Faction
        ActorValue aggAV = Game.GetFormFromFile(0x000002BC, "Fallout4.esm") as ActorValue
        ActorValue confAV = Game.GetFormFromFile(0x000002BD, "Fallout4.esm") as ActorValue
        ActorValue asstAV = Game.GetFormFromFile(0x000002BF, "Fallout4.esm") as ActorValue
        if gizmoAct != None && !gizmoAct.IsDead()
            if playerFactG != None && gizmoAct.IsInFaction(playerFactG)
                gizmoAct.RemoveFromFaction(playerFactG)
            endif
            if raiderFact != None && !gizmoAct.IsInFaction(raiderFact)
                gizmoAct.AddToFaction(raiderFact)
            endif
            if confAV != None
                gizmoAct.SetValue(confAV, 4.0)
            endif
            if asstAV != None
                gizmoAct.SetValue(asstAV, 2.0)
            endif
            if aggAV != None
                gizmoAct.SetValue(aggAV, 1.0)
            endif
            gizmoAct.EvaluatePackage()
        endif
        if izoAct != None && !izoAct.IsDead()
            if playerFactG != None && izoAct.IsInFaction(playerFactG)
                izoAct.RemoveFromFaction(playerFactG)
            endif
            if raiderFact != None && !izoAct.IsInFaction(raiderFact)
                izoAct.AddToFaction(raiderFact)
            endif
            if confAV != None
                izoAct.SetValue(confAV, 4.0)
            endif
            if asstAV != None
                izoAct.SetValue(asstAV, 2.0)
            endif
            if aggAV != None
                izoAct.SetValue(aggAV, 1.0)
            endif
            izoAct.EvaluatePackage()
        endif
        if gizmoAct != None && !gizmoAct.IsDead() && player != None && !player.IsDead()
            if izoAct != None && gizmoAct.GetCombatTarget() == izoAct
                gizmoAct.StopCombat()
            endif
            gizmoAct.StartCombat(player)
        endif
        if izoAct != None && !izoAct.IsDead() && player != None && !player.IsDead()
            if gizmoAct != None && izoAct.GetCombatTarget() == gizmoAct
                izoAct.StopCombat()
            endif
            izoAct.StartCombat(player)
        endif
    elseif auiStageID == 29
        SetObjectiveCompleted(15, True)
        SetObjectiveCompleted(20, True)
        if Self.IsObjectiveDisplayed(15)
            Self.SetObjectiveDisplayed(15, False, False)
        endif
        if Self.IsObjectiveDisplayed(20)
            Self.SetObjectiveDisplayed(20, False, False)
        endif
        TryClearVinnieAliasSafely()
        ForceQuestAlias(0, 0x000035DC)
        if !bUrnReturnedToNeal && !Self.IsObjectiveDisplayed(22)
            Self.SetObjectiveDisplayed(22, True, False)
        endif
        if !bGizmoResolved && !Self.IsObjectiveDisplayed(21)
            ForceQuestAlias(1, 0x000035DE)
            Self.SetObjectiveDisplayed(21, True, False)
        endif
        Self.SetActive(True)
    elseif auiStageID == 30
        SetObjectiveCompleted(15, True)
        SetObjectiveCompleted(20, True)
        SetObjectiveCompleted(21, True)
        SetObjectiveCompleted(22, True)
        if Self.IsObjectiveDisplayed(15)
            Self.SetObjectiveDisplayed(15, False, False)
        endif
        if Self.IsObjectiveDisplayed(20)
            Self.SetObjectiveDisplayed(20, False, False)
        endif
        if Self.IsObjectiveDisplayed(21)
            Self.SetObjectiveDisplayed(21, False, False)
        endif
        if Self.IsObjectiveDisplayed(22)
            Self.SetObjectiveDisplayed(22, False, False)
        endif
        TryClearGizmoAliasSafely()
        TryClearVinnieAliasSafely()
        ForceQuestAlias(0, 0x000035DC)
        if !Self.IsObjectiveDisplayed(30)
            Self.SetObjectiveDisplayed(30, True, False)
            Quest killianQ30 = Game.GetFormFromFile(0x00010000, "Vault13Chronicles.esp") as Quest
            if killianQ30 == None || killianQ30.GetStage() != 30
                Self.SetActive(True)
            endif
        endif
    elseif auiStageID == 40
        GrantSyndicateFinalReward()
        FinalizeSyndicateQuestCleanly()
    endif
EndEvent

Event OnInit()
    BindSyndicateListeners(False)
    Actor player = Game.GetPlayer()
    WorldSpace v13Wrld = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if player != None && v13Wrld != None && player.GetWorldSpace() == v13Wrld && Self.GetStage() < 40 && !Self.IsCompleted()
        StartTimer(2.5, 95)
    endif
EndEvent

Event OnQuestInit()
    BindSyndicateListeners(False)
    Actor player = Game.GetPlayer()
    WorldSpace v13Wrld = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if player != None && v13Wrld != None && player.GetWorldSpace() == v13Wrld && Self.GetStage() < 40 && !Self.IsCompleted()
        StartTimer(2.5, 95)
    endif
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    BindSyndicateListeners(False)
    SyncSyndicateProgressFlags()
    if Self.GetStage() >= 20 && Self.GetStage() < 40 && !Self.IsCompleted()
        CheckAdvanceToStage30()
    endif
    Actor player = Game.GetPlayer()
    WorldSpace v13Wrld = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if player != None && v13Wrld != None && player.GetWorldSpace() == v13Wrld && Self.GetStage() < 40 && !Self.IsCompleted()
        StartTimer(2.5, 95)
    endif
EndEvent

Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
    BindSyndicateListeners()
    if Self.GetStage() >= 20 && !Self.IsCompleted()
        CheckAdvanceToStage30()
    endif
EndEvent

Event ObjectReference.OnItemAdded(ObjectReference akSender, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
    Form tapeBase = Game.GetFormFromFile(0x0000145A, "Vault13Chronicles.esp")
    Form urnBase = Game.GetFormFromFile(0x0000145B, "Vault13Chronicles.esp")
    Form ledgerBase = Game.GetFormFromFile(0x0000145C, "Vault13Chronicles.esp")
    if akBaseItem == tapeBase && !bGizmoResolved
        NotifyGizmoTapeRecovered()
    elseif akBaseItem == urnBase && !bUrnRecovered
        NotifyNealUrnRecovered()
    elseif akBaseItem == ledgerBase && !bDocMorbidExposed
        NotifyDocMorbidLedgerRecovered()
    endif
EndEvent

Event ObjectReference.OnItemRemoved(ObjectReference akSender, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akDestContainer)
    Form tapeBase = Game.GetFormFromFile(0x0000145A, "Vault13Chronicles.esp")
    Form urnBase = Game.GetFormFromFile(0x0000145B, "Vault13Chronicles.esp")
    if akBaseItem == tapeBase && !bGizmoResolved
        NotifyGizmoTapeRecovered()
    elseif akBaseItem == urnBase && !bUrnRecovered
        NotifyNealUrnRecovered()
    endif
EndEvent

Event Actor.OnDeath(Actor akSender, Actor akKiller)
    Actor gizmoAct = Game.GetFormFromFile(0x000035DE, "Vault13Chronicles.esp") as Actor
    Actor vinnieAct = Game.GetFormFromFile(0x000035EC, "Vault13Chronicles.esp") as Actor
    if akSender == gizmoAct
        NotifyGizmoTapeRecovered()
    elseif akSender == vinnieAct
        NotifyNealUrnRecovered()
    endif
EndEvent

Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string apMaterial)
    Actor player = Game.GetPlayer()
    if player == None || akAggressor != (player as ObjectReference)
        if akTarget != None && player != None
            RegisterForHitEvent(akTarget, player, None, None, -1, -1, -1, -1, True)
        endif
        return
    endif
    Actor gizmoAct = Game.GetFormFromFile(0x000035DE, "Vault13Chronicles.esp") as Actor
    Actor izoAct = Game.GetFormFromFile(0x000035DF, "Vault13Chronicles.esp") as Actor
    Actor vinnieAct = Game.GetFormFromFile(0x000035EC, "Vault13Chronicles.esp") as Actor
    if Self.GetStage() < 20
        Self.SetStage(20)
    endif
    if (gizmoAct != None && akTarget == (gizmoAct as ObjectReference)) || (izoAct != None && akTarget == (izoAct as ObjectReference))
        if !bStg28Done
            Self.SetStage(28)
        endif
    elseif vinnieAct != None && akTarget == (vinnieAct as ObjectReference)
        if !bStg24Done
            Self.SetStage(24)
        endif
    endif
EndEvent

Event ObjectReference.OnActivate(ObjectReference akSender, ObjectReference akActionRef)
    if akActionRef != Game.GetPlayer()
        return
    endif
    ForceAllSyndicateAliases()
    Actor player = Game.GetPlayer()
    ObjectReference nealRef = Game.GetFormFromFile(0x000035DC, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference morbidRef = Game.GetFormFromFile(0x000035DD, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference coolerRef = Game.GetFormFromFile(0x000035E5, "Vault13Chronicles.esp") as ObjectReference
    Actor gizmoAct = Game.GetFormFromFile(0x000035DE, "Vault13Chronicles.esp") as Actor
    Actor izoAct = Game.GetFormFromFile(0x000035DF, "Vault13Chronicles.esp") as Actor
    Actor vinnieAct = Game.GetFormFromFile(0x000035EC, "Vault13Chronicles.esp") as Actor
    ObjectReference larsRef = Game.GetFormFromFile(0x000035C1, "Vault13Chronicles.esp") as ObjectReference
    Form tapeBase = Game.GetFormFromFile(0x0000145A, "Vault13Chronicles.esp")
    Form urnBase = Game.GetFormFromFile(0x0000145B, "Vault13Chronicles.esp")
    Topic synGreeting = Game.GetFormFromFile(0x00019001, "Vault13Chronicles.esp") as Topic

    if coolerRef != None && akSender == coolerRef
        if Self.GetStage() < 20
            Self.SetStage(20)
        endif
        if !bDocMorbidExposed
            NotifyDocMorbidLedgerRecovered()
        endif
        return
    endif

    if izoAct != None && akSender == (izoAct as ObjectReference)
        if !izoAct.IsDead() && !izoAct.IsInCombat()
            if Self.GetStage() < 20
                if Self.GetStage() < 15
                    Self.SetStage(15)
                endif
                ForceQuestAlias(0, 0x000035DC)
                if !Self.IsObjectiveDisplayed(15)
                    Self.SetObjectiveDisplayed(15, True, False)
                    Self.SetActive(True)
                endif
                Debug.Notification("Izo: «No buscas trabajo aquí si ni siquiera has hablado con Neal en El Pozo de la Escoria o con el alcalde Darkwater.»")
                return
            endif
            Debug.Notification("Izo (Guardaespaldas): «Si tienes negocios en el Casino, habla con el jefe Gizmo. Y mantén las manos lejos del arma.»")
            if gizmoAct != None && !gizmoAct.IsDead() && !bGizmoResolved
                StopAllSyndicateScenesExcept(1)
                sceneWaitTicks = 0
                StartTimer(1.2, 91)
            endif
        endif
        return
    endif

    if gizmoAct != None && akSender == (gizmoAct as ObjectReference)
        if gizmoAct.IsDead()
            if !bGizmoResolved
                NotifyGizmoTapeRecovered()
            endif
            return
        endif
        if Self.GetStage() < 20 && !gizmoAct.IsInCombat()
            Quest killianQAct = Game.GetFormFromFile(0x00010000, "Vault13Chronicles.esp") as Quest
            if killianQAct != None && killianQAct.GetStage() >= 20
                Self.SetStage(20)
            else
                if Self.GetStage() < 15
                    Self.SetStage(15)
                endif
                ForceQuestAlias(0, 0x000035DC)
                if !Self.IsObjectiveDisplayed(15)
                    Self.SetObjectiveDisplayed(15, True, False)
                    Self.SetActive(True)
                endif
                Debug.Notification("Gizmo: «¿Un morador husmeando en mi casino? Primero entérate en El Pozo de la Escoria de quién manda en Junktown.»")
                return
            endif
        endif
        if !bGizmoResolved
            if vinnieAct != None && !bStg24Done && !vinnieAct.IsDead()
                if vinnieAct.IsInCombat()
                    vinnieAct.StopCombat()
                    vinnieAct.StopCombatAlarm()
                endif
                if vinnieAct.Is3DLoaded() && (Math.Abs(vinnieAct.GetPositionX() + 2880.0) > 350.0 || Math.Abs(vinnieAct.GetPositionY() - 1580.0) > 350.0)
                    vinnieAct.SetPosition(-2880.0, 1580.0, 86.0)
                    vinnieAct.SetAngle(0.0, 0.0, 270.0)
                endif
            endif
            StopAllSyndicateScenesExcept(1)
            sceneWaitTicks = 0
            StartTimer(1.2, 91)
        endif
        return
    endif

    if vinnieAct != None && akSender == (vinnieAct as ObjectReference)
        if vinnieAct.IsDead()
            if !bUrnRecovered
                NotifyNealUrnRecovered()
            endif
            return
        endif
        if Self.GetStage() < 20 && !vinnieAct.IsInCombat()
            if Self.GetStage() < 15
                Self.SetStage(15)
            endif
            ForceQuestAlias(0, 0x000035DC)
            if !Self.IsObjectiveDisplayed(15)
                Self.SetObjectiveDisplayed(15, True, False)
                Self.SetActive(True)
            endif
            Debug.Notification("Vinnie (Skulz): «Los asuntos de El Pozo de la Escoria no te incumben todavía. Ve a hablar primero con Neal en la taberna.»")
            return
        endif
        if !bUrnRecovered
            StopAllSyndicateScenesExcept(3)
            sceneWaitTicks = 0
            StartTimer(1.2, 93)
        endif
        return
    endif

    if nealRef != None && akSender == nealRef
        if Self.GetStage() < 20
            Self.SetStage(20)
        endif
        Actor nealAct = nealRef as Actor
        SyncSyndicateProgressFlags()
        if bUrnRecovered && !bUrnReturnedToNeal
            DeliverUrnToNeal()
            if nealAct != None && synGreeting != None && !nealAct.IsDead() && !nealAct.IsTalking() && !nealAct.IsInDialogueWithPlayer()
                nealAct.Say(synGreeting)
            endif
        endif
        SyncSyndicateProgressFlags()
        if bUrnReturnedToNeal && bGizmoResolved
            if Self.GetStage() < 30
                Self.SetStage(30)
            endif
            GrantSyndicateFinalReward()
            return
        elseif bUrnReturnedToNeal && !bGizmoResolved
            SetObjectiveCompleted(22, True)
            if Self.IsObjectiveDisplayed(22)
                Self.SetObjectiveDisplayed(22, False, False)
            endif
            if Self.IsObjectiveDisplayed(30)
                Self.SetObjectiveDisplayed(30, False, False)
            endif
            ForceQuestAlias(1, 0x000035DE)
            if !Self.IsObjectiveDisplayed(21)
                Self.SetObjectiveDisplayed(21, True, False)
            endif
            Self.SetActive(True)
            Debug.Notification("Neal: «¡Gracias por devolverme la urna! Ahora obtén la Confesión de Gizmo en el Casino del Oeste para acabar con su sindicato.»")
            return
        endif
        StopAllSyndicateScenesExcept(2)
        if Self.GetStage() < 30 && !bUrnReturnedToNeal
            sceneWaitTicks = 0
            StartTimer(1.2, 92)
        endif
        return
    endif

    if morbidRef != None && akSender == morbidRef
        if Self.GetStage() < 20
            Self.SetStage(20)
        endif
        Actor morbidAct = morbidRef as Actor
        if player != None
            player.ResetHealthAndLimbs()
        endif
        StopAllSyndicateScenesExcept(4)
        if !bDocMorbidExposed
            sceneWaitTicks = 0
            StartTimer(1.2, 94)
        else
            Debug.Notification("Doc Morbid ha curado tus heridas en silencio.")
        endif
        return
    endif

    if larsRef != None && akSender == larsRef
        CheckLarsSyndicateReward()
    endif
EndEvent

Event OnTimer(int aiTimerID)
    if aiTimerID == 91
        Scene gizmoScn = Game.GetFormFromFile(0x00019100, "Vault13Chronicles.esp") as Scene
        Actor gizmoAct = Game.GetFormFromFile(0x000035DE, "Vault13Chronicles.esp") as Actor
        if gizmoScn != None && !bGizmoResolved && gizmoAct != None && !gizmoAct.IsDead()
            if !gizmoScn.IsPlaying() && !Utility.IsInMenuMode() && !gizmoAct.IsInDialogueWithPlayer() && !gizmoAct.IsTalking()
                ForceAllSyndicateAliases()
                StopAllSyndicateScenesExcept(1)
                gizmoScn.Start()
            elseif !gizmoScn.IsPlaying() && sceneWaitTicks < 15
                sceneWaitTicks += 1
                StartTimer(1.0, 91)
            endif
        endif
    elseif aiTimerID == 92
        Scene nealScn = Game.GetFormFromFile(0x00019101, "Vault13Chronicles.esp") as Scene
        Actor nealAct = Game.GetFormFromFile(0x000035DC, "Vault13Chronicles.esp") as Actor
        if nealScn != None && Self.GetStage() < 30 && nealAct != None
            if !nealScn.IsPlaying() && !Utility.IsInMenuMode() && !nealAct.IsInDialogueWithPlayer() && !nealAct.IsTalking()
                ForceAllSyndicateAliases()
                StopAllSyndicateScenesExcept(2)
                nealScn.Start()
            elseif !nealScn.IsPlaying() && sceneWaitTicks < 15
                sceneWaitTicks += 1
                StartTimer(1.0, 92)
            endif
        endif
    elseif aiTimerID == 93
        Scene vinnieScn = Game.GetFormFromFile(0x00019102, "Vault13Chronicles.esp") as Scene
        Actor vinnieAct = Game.GetFormFromFile(0x000035EC, "Vault13Chronicles.esp") as Actor
        if vinnieScn != None && !bUrnRecovered && vinnieAct != None && !vinnieAct.IsDead()
            if !vinnieScn.IsPlaying() && !Utility.IsInMenuMode() && !vinnieAct.IsInDialogueWithPlayer() && !vinnieAct.IsTalking()
                ForceAllSyndicateAliases()
                StopAllSyndicateScenesExcept(3)
                vinnieScn.Start()
            elseif !vinnieScn.IsPlaying() && sceneWaitTicks < 15
                sceneWaitTicks += 1
                StartTimer(1.0, 93)
            endif
        endif
    elseif aiTimerID == 94
        Scene morbidScn = Game.GetFormFromFile(0x00019103, "Vault13Chronicles.esp") as Scene
        Actor morbidAct = Game.GetFormFromFile(0x000035DD, "Vault13Chronicles.esp") as Actor
        if morbidScn != None && !bDocMorbidExposed && morbidAct != None
            if !morbidScn.IsPlaying() && !Utility.IsInMenuMode() && !morbidAct.IsInDialogueWithPlayer() && !morbidAct.IsTalking()
                ForceAllSyndicateAliases()
                StopAllSyndicateScenesExcept(4)
                morbidScn.Start()
            elseif !morbidScn.IsPlaying() && sceneWaitTicks < 15
                sceneWaitTicks += 1
                StartTimer(1.0, 94)
            endif
        endif
    elseif aiTimerID == 95
        Actor player95 = Game.GetPlayer()
        WorldSpace v13Wrld95 = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
        if player95 == None || v13Wrld95 == None || player95.GetWorldSpace() != v13Wrld95 || Self.GetStage() >= 40 || Self.IsCompleted()
            return
        endif
        SyncSyndicateProgressFlags()
        if bUrnRecovered || bGizmoResolved || (Self.GetStage() >= 20 && Self.GetStage() < 40)
            CheckAdvanceToStage30()
        endif
        RefreshJunktownSyndicateLayout()
        StartTimer(2.0, 95)
    elseif aiTimerID == 96
        if bGizmoResolved
            TryClearGizmoAliasSafely()
        endif
        if bUrnRecovered
            TryClearVinnieAliasSafely()
        endif
        if Self.IsCompleted() || Self.GetStage() >= 40 || Self.IsStageDone(40) || (bFinalRewardGranted && bUrnReturnedToNeal)
            FinalizeSyndicateQuestCleanly()
        endif
    elseif aiTimerID == 97
        Scene gizmo97 = Game.GetFormFromFile(0x00019100, "Vault13Chronicles.esp") as Scene
        Scene vinnie97 = Game.GetFormFromFile(0x00019102, "Vault13Chronicles.esp") as Scene
        Scene morbid97 = Game.GetFormFromFile(0x00019103, "Vault13Chronicles.esp") as Scene
        Actor gizmoA97 = Game.GetFormFromFile(0x000035DE, "Vault13Chronicles.esp") as Actor
        Actor vinnieA97 = Game.GetFormFromFile(0x000035EC, "Vault13Chronicles.esp") as Actor
        Actor morbidA97 = Game.GetFormFromFile(0x000035DD, "Vault13Chronicles.esp") as Actor
        bool stillTalking = False
        if gizmo97 != None && gizmo97.IsPlaying()
            if gizmoA97 != None && (gizmoA97.IsTalking() || gizmoA97.IsInDialogueWithPlayer())
                stillTalking = True
            elseif bGizmoResolved
                gizmo97.Stop()
            endif
        endif
        if vinnie97 != None && vinnie97.IsPlaying()
            if vinnieA97 != None && (vinnieA97.IsTalking() || vinnieA97.IsInDialogueWithPlayer())
                stillTalking = True
            elseif bUrnRecovered
                vinnie97.Stop()
            endif
        endif
        if morbid97 != None && morbid97.IsPlaying()
            if morbidA97 != None && (morbidA97.IsTalking() || morbidA97.IsInDialogueWithPlayer())
                stillTalking = True
            elseif bDocMorbidExposed
                morbid97.Stop()
            endif
        endif
        if stillTalking && sceneWaitTicks < 5
            sceneWaitTicks += 1
            StartTimer(0.8, 97)
            return
        endif
        StartTimer(0.25, 96)
    endif
EndEvent
