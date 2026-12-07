Scriptname V13SideQuestAdytumWarScript extends Quest

bool bStg20Notified = False
bool bStg25Notified = False
bool bStg30Notified = False
bool bStg35Notified = False
bool bRewardGranted = False
bool bHoloRecovered = False
bool bBladesArmed = False
bool bRegulatorsTurnedHostile = False
bool bRegulatorsPeacefulSurrender = False
bool bWarMenuBusy = False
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

bool Function IsAnyAdytumWarScenePlaying()
    Scene zScn = Game.GetFormFromFile(0x000D2100, "Vault13Chronicles.esp") as Scene
    Scene rScn = Game.GetFormFromFile(0x000D2101, "Vault13Chronicles.esp") as Scene
    Scene cScn = Game.GetFormFromFile(0x000D7500, "Vault13Chronicles.esp") as Scene
    Scene gScn = Game.GetFormFromFile(0x000D7700, "Vault13Chronicles.esp") as Scene
    if (zScn != None && zScn.IsPlaying()) || (rScn != None && rScn.IsPlaying()) || (cScn != None && cScn.IsPlaying()) || (gScn != None && gScn.IsPlaying())
        return True
    endif
    return False
EndFunction

Function ClearQuestAlias(int aiAliasID)
    ReferenceAlias al = Self.GetAlias(aiAliasID) as ReferenceAlias
    if al != None && al.GetReference() != None
        al.Clear()
    endif
EndFunction

Function ForceAllAdytumWarAliases()
    int stg = Self.GetStage()
    if Self.IsCompleted() || stg >= 40 || Self.IsStageDone(40) || bRewardGranted
        if !IsAnyAdytumWarScenePlaying()
            ClearQuestAlias(0)
            ClearQuestAlias(1)
            ClearQuestAlias(9)
            ClearQuestAlias(10)
            ClearQuestAlias(11)
        else
            StartTimer(1.2, 97)
        endif
        return
    endif
    ForceQuestAlias(0, 0x00003621)
    ForceQuestAlias(2, 0x00003005)
    ForceQuestAlias(3, 0x00002003)
    ForceQuestAlias(4, 0x00003520)
    ForceQuestAlias(5, 0x00002101)
    ForceQuestAlias(6, 0x00003501)
    ForceQuestAlias(7, 0x00002206)
    ForceQuestAlias(8, 0x00002035)
    ForceQuestAlias(9, 0x00003624)
    ForceQuestAlias(10, 0x00003622)
    ForceQuestAlias(11, 0x000035D4)
    if stg == 20
        ForceQuestAlias(1, 0x00003624)
    elseif stg == 25
        ForceQuestAlias(1, 0x00003621)
    elseif stg == 30
        Actor calebAct = Game.GetFormFromFile(0x00003622, "Vault13Chronicles.esp") as Actor
        if calebAct != None && !calebAct.IsDead()
            ForceQuestAlias(1, 0x00003622)
        else
            ForceQuestAlias(1, 0x00003623)
        endif
    elseif stg == 35
        ForceQuestAlias(1, 0x00003621)
    endif
EndFunction

bool Function IsAdytumLiberated()
    return Self.IsCompleted() || Self.GetStage() >= 40
EndFunction

bool Function AreBladesArmed()
    return bBladesArmed
EndFunction

Function StopAdytumWarScenes(int aiKeepSlot = 0)
    Scene zimmScene = Game.GetFormFromFile(0x000D2100, "Vault13Chronicles.esp") as Scene
    Scene razorScene = Game.GetFormFromFile(0x000D2101, "Vault13Chronicles.esp") as Scene
    Scene calebScene = Game.GetFormFromFile(0x000D7500, "Vault13Chronicles.esp") as Scene
    Scene gabrielScene = Game.GetFormFromFile(0x000D7700, "Vault13Chronicles.esp") as Scene
    if aiKeepSlot != 1 && zimmScene != None && zimmScene.IsPlaying()
        zimmScene.Stop()
    endif
    if aiKeepSlot != 2 && razorScene != None && razorScene.IsPlaying()
        razorScene.Stop()
    endif
    if aiKeepSlot != 3 && calebScene != None && calebScene.IsPlaying()
        calebScene.Stop()
    endif
    if aiKeepSlot != 4 && gabrielScene != None && gabrielScene.IsPlaying()
        gabrielScene.Stop()
    endif
EndFunction

Function RefreshAdytumWarLayout()
    Actor pWar = Game.GetPlayer()
    WorldSpace caliWar = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if pWar == None || caliWar == None || pWar.GetWorldSpace() != caliWar
        return
    endif
    Faction playerFact = Game.GetFormFromFile(0x0001C21C, "Fallout4.esm") as Faction
    Faction raiderFact = Game.GetFormFromFile(0x0001CBED, "Fallout4.esm") as Faction
    ActorValue aggrLayAV = Game.GetFormFromFile(0x000002BC, "Fallout4.esm") as ActorValue
    ActorValue confLayAV = Game.GetFormFromFile(0x000002BD, "Fallout4.esm") as ActorValue
    ActorValue asstLayAV = Game.GetFormFromFile(0x000002BF, "Fallout4.esm") as ActorValue
    Actor zimmAct = Game.GetFormFromFile(0x00003621, "Vault13Chronicles.esp") as Actor
    if zimmAct != None && !zimmAct.IsDead() && zimmAct.Is3DLoaded()
        if !zimmAct.IsInCombat() && !zimmAct.IsTalking()
            if Math.Abs(zimmAct.GetPositionX() + 6800.0) > 55.0 || Math.Abs(zimmAct.GetPositionY() + 33180.0) > 55.0
                zimmAct.SetPosition(-6800.0, -33180.0, 40.0)
                zimmAct.SetAngle(0.0, 0.0, 180.0)
            endif
        endif
    endif
    Actor razorAct = Game.GetFormFromFile(0x00003624, "Vault13Chronicles.esp") as Actor
    if razorAct != None && !razorAct.IsDead() && razorAct.Is3DLoaded()
        if !razorAct.IsInCombat() && !razorAct.IsTalking()
            if Math.Abs(razorAct.GetPositionX() - 2200.0) > 55.0 || Math.Abs(razorAct.GetPositionY() + 31600.0) > 55.0
                razorAct.SetPosition(2200.0, -31600.0, 40.0)
                razorAct.SetAngle(0.0, 0.0, 270.0)
            endif
            Form roadLeathers = Game.GetFormFromFile(0x000AF0E2, "Fallout4.esm")
            if roadLeathers != None && !razorAct.IsEquipped(roadLeathers)
                Outfit razorOtft = Game.GetFormFromFile(0x0000103B, "Vault13Chronicles.esp") as Outfit
                if razorOtft != None
                    razorAct.SetOutfit(razorOtft, False)
                endif
                if razorAct.GetItemCount(roadLeathers) == 0
                    razorAct.AddItem(roadLeathers, 1, True)
                endif
                razorAct.EquipItem(roadLeathers, False, True)
                int[] razorPieces = new int[5]
                razorPieces[0] = 0x0007B9C6
                razorPieces[1] = 0x0007B9C7
                razorPieces[2] = 0x0007B9C3
                razorPieces[3] = 0x0007B9C4
                razorPieces[4] = 0x0007B9C5
                int rpIdx = 0
                while rpIdx < 5
                    Form rpItem = Game.GetFormFromFile(razorPieces[rpIdx], "Fallout4.esm")
                    if rpItem != None
                        if razorAct.GetItemCount(rpItem) == 0
                            razorAct.AddItem(rpItem, 1, True)
                        endif
                        razorAct.EquipItem(rpItem, False, True)
                    endif
                    rpIdx += 1
                endwhile
                Form oldGreaser = Game.GetFormFromFile(0x0014BF50, "Fallout4.esm")
                if oldGreaser != None && razorAct.GetItemCount(oldGreaser) > 0
                    razorAct.RemoveItem(oldGreaser, razorAct.GetItemCount(oldGreaser), True)
                endif
            endif
        endif
    endif
    Actor bladesMAct = Game.GetFormFromFile(0x0000366A, "Vault13Chronicles.esp") as Actor
    if bladesMAct != None && !bladesMAct.IsDead() && bladesMAct.Is3DLoaded()
        if !bladesMAct.IsInCombat() && !bladesMAct.IsTalking()
            if Math.Abs(bladesMAct.GetPositionX() - 2340.0) > 55.0 || Math.Abs(bladesMAct.GetPositionY() + 31440.0) > 55.0
                bladesMAct.SetPosition(2340.0, -31440.0, 40.0)
                bladesMAct.SetAngle(0.0, 0.0, 255.0)
            endif
        endif
    endif
    Actor bladesFAct = Game.GetFormFromFile(0x0000366B, "Vault13Chronicles.esp") as Actor
    if bladesFAct != None && !bladesFAct.IsDead() && bladesFAct.Is3DLoaded()
        if !bladesFAct.IsInCombat() && !bladesFAct.IsTalking()
            if Math.Abs(bladesFAct.GetPositionX() - 2340.0) > 55.0 || Math.Abs(bladesFAct.GetPositionY() + 31760.0) > 55.0
                bladesFAct.SetPosition(2340.0, -31760.0, 40.0)
                bladesFAct.SetAngle(0.0, 0.0, 285.0)
            endif
        endif
    endif
    Actor calebAct = Game.GetFormFromFile(0x00003622, "Vault13Chronicles.esp") as Actor
    Actor regGuardAct = Game.GetFormFromFile(0x00003623, "Vault13Chronicles.esp") as Actor
    if calebAct != None && !calebAct.IsDead()
        if !bRegulatorsTurnedHostile && Self.GetStage() < 30
            if calebAct.Is3DLoaded()
                if raiderFact != None && calebAct.IsInFaction(raiderFact)
                    calebAct.RemoveFromFaction(raiderFact)
                endif
                if playerFact != None && !calebAct.IsInFaction(playerFact)
                    calebAct.AddToFaction(playerFact)
                endif
                if aggrLayAV != None
                    calebAct.SetValue(aggrLayAV, 0.0)
                endif
                if !calebAct.IsInCombat() && !calebAct.IsTalking()
                    if Math.Abs(calebAct.GetPositionX() + 8400.0) > 55.0 || Math.Abs(calebAct.GetPositionY() + 34650.0) > 55.0
                        calebAct.SetPosition(-8400.0, -34650.0, 40.0)
                        calebAct.SetAngle(0.0, 0.0, 45.0)
                    endif
                endif
            endif
        elseif bRegulatorsTurnedHostile || Self.GetStage() == 30
            if playerFact != None && calebAct.IsInFaction(playerFact)
                calebAct.RemoveFromFaction(playerFact)
            endif
            if raiderFact != None && !calebAct.IsInFaction(raiderFact)
                calebAct.AddToFaction(raiderFact)
            endif
            if aggrLayAV != None
                calebAct.SetValue(aggrLayAV, 1.0)
            endif
            if confLayAV != None
                calebAct.SetValue(confLayAV, 4.0)
            endif
            if asstLayAV != None
                calebAct.SetValue(asstLayAV, 2.0)
            endif
            calebAct.EvaluatePackage()
            if regGuardAct != None && calebAct.GetCombatTarget() == regGuardAct
                calebAct.StopCombat()
            endif
            if calebAct.Is3DLoaded() && !calebAct.IsInCombat()
                calebAct.StartCombat(pWar)
            endif
        endif
    endif
    if regGuardAct != None && !regGuardAct.IsDead()
        if !bRegulatorsTurnedHostile && Self.GetStage() < 30
            if regGuardAct.Is3DLoaded()
                if raiderFact != None && regGuardAct.IsInFaction(raiderFact)
                    regGuardAct.RemoveFromFaction(raiderFact)
                endif
                if playerFact != None && !regGuardAct.IsInFaction(playerFact)
                    regGuardAct.AddToFaction(playerFact)
                endif
                if aggrLayAV != None
                    regGuardAct.SetValue(aggrLayAV, 0.0)
                endif
                if !regGuardAct.IsInCombat()
                    if Math.Abs(regGuardAct.GetPositionX() + 8220.0) > 55.0 || Math.Abs(regGuardAct.GetPositionY() + 34520.0) > 55.0
                        regGuardAct.SetPosition(-8220.0, -34520.0, 40.0)
                        regGuardAct.SetAngle(0.0, 0.0, 45.0)
                    endif
                endif
            endif
        elseif bRegulatorsTurnedHostile || Self.GetStage() == 30
            if playerFact != None && regGuardAct.IsInFaction(playerFact)
                regGuardAct.RemoveFromFaction(playerFact)
            endif
            if raiderFact != None && !regGuardAct.IsInFaction(raiderFact)
                regGuardAct.AddToFaction(raiderFact)
            endif
            if aggrLayAV != None
                regGuardAct.SetValue(aggrLayAV, 1.0)
            endif
            if confLayAV != None
                regGuardAct.SetValue(confLayAV, 4.0)
            endif
            if asstLayAV != None
                regGuardAct.SetValue(asstLayAV, 2.0)
            endif
            regGuardAct.EvaluatePackage()
            if calebAct != None && regGuardAct.GetCombatTarget() == calebAct
                regGuardAct.StopCombat()
            endif
            if regGuardAct.Is3DLoaded() && !regGuardAct.IsInCombat()
                regGuardAct.StartCombat(pWar)
            endif
        endif
    endif
EndFunction

Function TurnRegulatorsHostile()
    bRegulatorsTurnedHostile = True
    Scene calebStop = Game.GetFormFromFile(0x000D7500, "Vault13Chronicles.esp") as Scene
    if calebStop != None && calebStop.IsPlaying()
        calebStop.Stop()
    endif
    Actor player = Game.GetPlayer()
    Faction playerFact = Game.GetFormFromFile(0x0001C21C, "Fallout4.esm") as Faction
    Faction raiderFact = Game.GetFormFromFile(0x0001CBED, "Fallout4.esm") as Faction
    ActorValue aggressionAV = Game.GetFormFromFile(0x000002BC, "Fallout4.esm") as ActorValue
    ActorValue confidenceAV = Game.GetFormFromFile(0x000002BD, "Fallout4.esm") as ActorValue
    ActorValue assistanceAV = Game.GetFormFromFile(0x000002BF, "Fallout4.esm") as ActorValue
    Actor calebAct = Game.GetFormFromFile(0x00003622, "Vault13Chronicles.esp") as Actor
    Actor regGuardAct = Game.GetFormFromFile(0x00003623, "Vault13Chronicles.esp") as Actor
    if calebAct != None && !calebAct.IsDead()
        if playerFact != None && calebAct.IsInFaction(playerFact)
            calebAct.RemoveFromFaction(playerFact)
        endif
        if raiderFact != None && !calebAct.IsInFaction(raiderFact)
            calebAct.AddToFaction(raiderFact)
        endif
        if aggressionAV != None
            calebAct.SetValue(aggressionAV, 1.0)
        endif
        if confidenceAV != None
            calebAct.SetValue(confidenceAV, 4.0)
        endif
        if assistanceAV != None
            calebAct.SetValue(assistanceAV, 2.0)
        endif
        calebAct.EvaluatePackage()
    endif
    if regGuardAct != None && !regGuardAct.IsDead()
        if playerFact != None && regGuardAct.IsInFaction(playerFact)
            regGuardAct.RemoveFromFaction(playerFact)
        endif
        if raiderFact != None && !regGuardAct.IsInFaction(raiderFact)
            regGuardAct.AddToFaction(raiderFact)
        endif
        if aggressionAV != None
            regGuardAct.SetValue(aggressionAV, 1.0)
        endif
        if confidenceAV != None
            regGuardAct.SetValue(confidenceAV, 4.0)
        endif
        if assistanceAV != None
            regGuardAct.SetValue(assistanceAV, 2.0)
        endif
        regGuardAct.EvaluatePackage()
    endif
    if calebAct != None && !calebAct.IsDead()
        if regGuardAct != None && calebAct.GetCombatTarget() == regGuardAct
            calebAct.StopCombat()
        endif
        if player != None && calebAct.Is3DLoaded()
            calebAct.StartCombat(player)
        endif
    endif
    if regGuardAct != None && !regGuardAct.IsDead()
        if calebAct != None && regGuardAct.GetCombatTarget() == calebAct
            regGuardAct.StopCombat()
        endif
        if player != None && regGuardAct.Is3DLoaded()
            regGuardAct.StartCombat(player)
        endif
    endif
    if Self.GetStage() < 30
        Self.SetStage(30)
    else
        CheckRegulatorsDefeated()
    endif
EndFunction

Function CheckRegulatorsDefeated()
    if Self.IsCompleted() || Self.GetStage() >= 35
        return
    endif
    Actor calebAct = Game.GetFormFromFile(0x00003622, "Vault13Chronicles.esp") as Actor
    Actor regGuardAct = Game.GetFormFromFile(0x00003623, "Vault13Chronicles.esp") as Actor
    bool calebDown = (calebAct == None || calebAct.IsDead())
    bool guardDown = (regGuardAct == None || regGuardAct.IsDead())
    if bRegulatorsPeacefulSurrender || (calebDown && guardDown)
        Self.SetStage(35)
    elseif Self.GetStage() == 30
        ForceAllAdytumWarAliases()
    endif
EndFunction

Function GrantBladesWeapons()
    if bBladesArmed
        return
    endif
    bBladesArmed = True
    Actor razorAct = Game.GetFormFromFile(0x00003624, "Vault13Chronicles.esp") as Actor
    Form wLaser = Game.GetFormFromFile(0x0009983B, "Fallout4.esm")
    Form aCell = Game.GetFormFromFile(0x000C1897, "Fallout4.esm")
    if razorAct != None && !razorAct.IsDead()
        if wLaser != None && razorAct.GetItemCount(wLaser) == 0
            razorAct.AddItem(wLaser, 1, True)
            razorAct.EquipItem(wLaser, False, True)
        endif
        if aCell != None && razorAct.GetItemCount(aCell) < 40
            razorAct.AddItem(aCell, 60, True)
        endif
    endif
    Actor bladesMG = Game.GetFormFromFile(0x0000366A, "Vault13Chronicles.esp") as Actor
    if bladesMG != None && !bladesMG.IsDead()
        if wLaser != None && bladesMG.GetItemCount(wLaser) == 0
            bladesMG.AddItem(wLaser, 1, True)
            bladesMG.EquipItem(wLaser, False, True)
        endif
        if aCell != None && bladesMG.GetItemCount(aCell) < 40
            bladesMG.AddItem(aCell, 60, True)
        endif
    endif
    Actor bladesFG = Game.GetFormFromFile(0x0000366B, "Vault13Chronicles.esp") as Actor
    if bladesFG != None && !bladesFG.IsDead()
        if wLaser != None && bladesFG.GetItemCount(wLaser) == 0
            bladesFG.AddItem(wLaser, 1, True)
            bladesFG.EquipItem(wLaser, False, True)
        endif
        if aCell != None && bladesFG.GetItemCount(aCell) < 40
            bladesFG.AddItem(aCell, 60, True)
        endif
    endif
    if IsObjectiveDisplayed(26)
        SetObjectiveCompleted(26, True)
    endif
    Game.RewardPlayerXP(200)
    Debug.Notification("¡Gabriel y los Gun Runners han armado a Razor y a Los Espadas para liberar Adytum! (+200 XP)")
EndFunction

Function HandleGabrielBladesSupply()
    if bWarMenuBusy
        return
    endif
    if Self.IsCompleted() || Self.GetStage() >= 40 || Self.IsStageDone(40) || bRewardGranted
        Debug.Notification("Gabriel: «Adytum ya es libre y nuestras caravanas con Los Espadas fluyen sin peajes.»")
        return
    endif
    if bBladesArmed
        Debug.Notification("Gabriel: «Mis cajas de rifles láser ya están en manos de Razor y Los Espadas.»")
        return
    endif
    Quest motherQ = Game.GetFormFromFile(0x00014000, "Vault13Chronicles.esp") as Quest
    if motherQ != None && (motherQ.IsCompleted() || motherQ.GetStage() >= 30)
        GrantBladesWeapons()
        return
    endif
    if !Self.IsRunning()
        Self.Start()
    endif
    Scene gabrielBySc = Game.GetFormFromFile(0x00014100, "Vault13Chronicles.esp") as Scene
    if gabrielBySc != None && gabrielBySc.IsPlaying()
        gabrielBySc.Stop()
    endif
    StopAdytumWarScenes(4)
    ForceQuestAlias(11, 0x000035D4)
    Actor gabrielAct = Game.GetFormFromFile(0x000035D4, "Vault13Chronicles.esp") as Actor
    if gabrielAct != None
        gabrielAct.AllowPCDialogue(True)
    endif
    sceneWaitTicks = 0
    StartTimer(0.25, 93)
EndFunction

Function NotifyCalebHoloRecovered()
    if bHoloRecovered || Self.IsCompleted() || Self.GetStage() >= 40 || Self.IsStageDone(40) || bRewardGranted
        return
    endif
    bHoloRecovered = True
    if !Self.IsRunning() && !Self.IsCompleted()
        Self.Start()
    endif
    if Self.GetStage() < 25
        Self.SetStage(25)
    endif
EndFunction

Function BindAdytumWarListeners(bool abRefreshLayout = True)
    if Self.IsCompleted() || Self.GetStage() >= 40 || Self.IsStageDone(40) || bRewardGranted
        bRewardGranted = True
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
    Actor player = Game.GetPlayer()
    Form holoBase = Game.GetFormFromFile(0x00001560, "Vault13Chronicles.esp")
    if !Self.IsCompleted() && player != None && holoBase != None && player.GetItemCount(holoBase) > 0
        int curStg = Self.GetStage()
        if curStg >= 11 && curStg < 25
            bHoloRecovered = True
            Self.SetStage(25)
        endif
    endif
    ForceAllAdytumWarAliases()
    if abRefreshLayout
        RefreshAdytumWarLayout()
    endif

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

    ObjectReference zimmRef = Game.GetFormFromFile(0x00003621, "Vault13Chronicles.esp") as ObjectReference
    if zimmRef != None
        RegisterForRemoteEvent(zimmRef, "OnActivate")
    endif
    ObjectReference razorRef = Game.GetFormFromFile(0x00003624, "Vault13Chronicles.esp") as ObjectReference
    if razorRef != None
        RegisterForRemoteEvent(razorRef, "OnActivate")
    endif
    Actor calebAct = Game.GetFormFromFile(0x00003622, "Vault13Chronicles.esp") as Actor
    if calebAct != None
        RegisterForRemoteEvent(calebAct as ObjectReference, "OnActivate")
        RegisterForRemoteEvent(calebAct, "OnDeath")
        RegisterForHitEvent(calebAct)
    endif
    Actor regGuardAct = Game.GetFormFromFile(0x00003623, "Vault13Chronicles.esp") as Actor
    if regGuardAct != None
        RegisterForRemoteEvent(regGuardAct as ObjectReference, "OnActivate")
        RegisterForRemoteEvent(regGuardAct, "OnDeath")
        RegisterForHitEvent(regGuardAct)
    endif
    if Self.GetStage() == 30
        CheckRegulatorsDefeated()
    endif
EndFunction

Event OnInit()
    BindAdytumWarListeners(False)
    Actor player = Game.GetPlayer()
    WorldSpace caliWorld = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if player != None && caliWorld != None && player.GetWorldSpace() == caliWorld
        StartTimer(2.5, 98)
    endif
EndEvent

Event OnQuestInit()
    BindAdytumWarListeners(False)
    Actor player = Game.GetPlayer()
    WorldSpace caliWorld = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if player != None && caliWorld != None && player.GetWorldSpace() == caliWorld
        StartTimer(2.5, 98)
    endif
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    BindAdytumWarListeners(False)
    Actor player = Game.GetPlayer()
    WorldSpace caliWorld = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if player != None && caliWorld != None && player.GetWorldSpace() == caliWorld
        StartTimer(2.5, 98)
    endif
EndEvent

Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
    BindAdytumWarListeners()
EndEvent

Event ObjectReference.OnItemAdded(ObjectReference akSender, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akSourceContainer)
    Form holoBase = Game.GetFormFromFile(0x00001560, "Vault13Chronicles.esp")
    if akBaseItem == holoBase
        NotifyCalebHoloRecovered()
    endif
EndEvent

Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string asMaterialName)
    Actor player = Game.GetPlayer()
    Actor aggAct = akAggressor as Actor
    bool isPlayerHit = (player != None && akAggressor == (player as ObjectReference)) || (aggAct != None && aggAct.IsPlayerTeammate())
    Actor calebAct = Game.GetFormFromFile(0x00003622, "Vault13Chronicles.esp") as Actor
    Actor regGuardAct = Game.GetFormFromFile(0x00003623, "Vault13Chronicles.esp") as Actor
    if isPlayerHit && (akTarget == calebAct || akTarget == regGuardAct)
        if Self.GetStage() < 20
            Self.SetStage(20)
        endif
        TurnRegulatorsHostile()
    else
        if calebAct != None && !calebAct.IsDead()
            RegisterForHitEvent(calebAct)
        endif
        if regGuardAct != None && !regGuardAct.IsDead()
            RegisterForHitEvent(regGuardAct)
        endif
    endif
EndEvent

Event Actor.OnDeath(Actor akSender, Actor akKiller)
    Actor calebAct = Game.GetFormFromFile(0x00003622, "Vault13Chronicles.esp") as Actor
    Actor regGuardAct = Game.GetFormFromFile(0x00003623, "Vault13Chronicles.esp") as Actor
    if akSender == calebAct || akSender == regGuardAct
        bRegulatorsTurnedHostile = True
        if Self.GetStage() < 30
            Self.SetStage(30)
        endif
        CheckRegulatorsDefeated()
    endif
EndEvent

Event ObjectReference.OnActivate(ObjectReference akSender, ObjectReference akActionRef)
    if akActionRef != Game.GetPlayer() || bWarMenuBusy
        return
    endif
    Actor player = Game.GetPlayer()
    ObjectReference zimmRef = Game.GetFormFromFile(0x00003621, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference calebRef = Game.GetFormFromFile(0x00003622, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference regGuardRef = Game.GetFormFromFile(0x00003623, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference razorRef = Game.GetFormFromFile(0x00003624, "Vault13Chronicles.esp") as ObjectReference
    Form holoBase = Game.GetFormFromFile(0x00001560, "Vault13Chronicles.esp")
    int stg = Self.GetStage()
    if Self.IsCompleted() || Self.IsStageDone(40) || bRewardGranted
        bRewardGranted = True
        stg = 40
    endif

    if akSender == zimmRef
        if stg == 35 && !Self.IsCompleted()
            Self.SetStage(40)
            return
        elseif stg == 25 || (holoBase != None && player != None && player.GetItemCount(holoBase) > 0 && stg < 30)
            StopAdytumWarScenes(0)
            if holoBase != None && player != None && player.GetItemCount(holoBase) > 0
                player.RemoveItem(holoBase, 1, True)
            endif
            Debug.Notification("Alcalde Zimmerman: «¡Dios mío... Caleb asesinó a mi propio hijo Josh! ¡Guardias, acabad con los Reguladores!»")
            TurnRegulatorsHostile()
            return
        elseif stg < 25
            if stg < 20
                Self.SetStage(20)
            endif
            StopAdytumWarScenes(1)
            sceneWaitTicks = 0
            StartTimer(0.4, 91)
            return
        endif
    elseif akSender == razorRef
        if stg < 20
            if stg < 12
                Self.SetStage(12)
            endif
            ForceQuestAlias(0, 0x00003621)
            if !IsObjectiveDisplayed(12)
                SetObjectiveDisplayed(12, True, False)
                Self.SetActive(True)
            endif
            Debug.Notification("Razor: «No confío en desconocidos que entran desde las puertas de Caleb. Ve a hablar primero con el alcalde Jon Zimmerman en Adytum.»")
            return
        endif
        if stg == 35 && !Self.IsCompleted()
            Self.SetStage(40)
            return
        endif
        if holoBase != None && player != None && player.GetItemCount(holoBase) == 0 && !bHoloRecovered
            player.AddItem(holoBase, 1, False)
            NotifyCalebHoloRecovered()
        elseif stg < 25
            Self.SetStage(25)
        endif
        StopAdytumWarScenes(2)
        if Self.GetStage() < 35
            sceneWaitTicks = 0
            StartTimer(0.4, 92)
        endif
    elseif akSender == calebRef
        Actor calebAct = calebRef as Actor
        if calebAct != None && !calebAct.IsDead() && !calebAct.IsInCombat()
            if stg < 20
                if stg < 12
                    Self.SetStage(12)
                endif
                ForceQuestAlias(0, 0x00003621)
                if !IsObjectiveDisplayed(12)
                    SetObjectiveDisplayed(12, True, False)
                    Self.SetActive(True)
                endif
                Debug.Notification("Caleb: «Circula, forastero. En Adytum los asuntos oficiales los trata el alcalde Jon Zimmerman.»")
                return
            endif
            if !bRegulatorsTurnedHostile && !bRegulatorsPeacefulSurrender && stg < 35 && (stg >= 25 || bHoloRecovered || (holoBase != None && player != None && player.GetItemCount(holoBase) > 0))
                StopAdytumWarScenes(3)
                ForceQuestAlias(10, 0x00003622)
                calebAct.AllowPCDialogue(True)
                sceneWaitTicks = 0
                StartTimer(0.4, 95)
                return
            endif
        endif
    elseif regGuardRef != None && akSender == regGuardRef
        Actor regAct = regGuardRef as Actor
        if regAct != None && !regAct.IsDead() && !regAct.IsInCombat()
            if stg < 20
                if stg < 12
                    Self.SetStage(12)
                endif
                ForceQuestAlias(0, 0x00003621)
                if !IsObjectiveDisplayed(12)
                    SetObjectiveDisplayed(12, True, False)
                    Self.SetActive(True)
                endif
                Debug.Notification("Regulador: «Si tienes asuntos en Adytum, habla directamente con el alcalde Jon Zimmerman.»")
            else
                Debug.Notification("Regulador: «Aquí mandan Caleb y los Reguladores. Habla con él junto a la puerta.»")
            endif
        endif
    endif
EndEvent

Event OnTimer(int aiTimerID)
    if aiTimerID == 91
        Scene zimmScene = Game.GetFormFromFile(0x000D2100, "Vault13Chronicles.esp") as Scene
        Actor zimmAct = Game.GetFormFromFile(0x00003621, "Vault13Chronicles.esp") as Actor
        if Self.IsRunning() && zimmScene != None && Self.GetStage() < 25
            if Utility.IsInMenuMode() || (zimmAct != None && (zimmAct.IsInDialogueWithPlayer() || zimmAct.IsTalking()))
                if sceneWaitTicks < 4
                    sceneWaitTicks += 1
                    StartTimer(0.4, 91)
                endif
            elseif !zimmScene.IsPlaying()
                sceneWaitTicks = 0
                ForceAllAdytumWarAliases()
                StopAdytumWarScenes(1)
                zimmScene.Start()
            endif
        endif
    elseif aiTimerID == 92
        Scene razorScene = Game.GetFormFromFile(0x000D2101, "Vault13Chronicles.esp") as Scene
        Actor razorAct = Game.GetFormFromFile(0x00003624, "Vault13Chronicles.esp") as Actor
        if Self.IsRunning() && razorScene != None && Self.GetStage() < 35
            if Utility.IsInMenuMode() || (razorAct != None && (razorAct.IsInDialogueWithPlayer() || razorAct.IsTalking()))
                if sceneWaitTicks < 4
                    sceneWaitTicks += 1
                    StartTimer(0.4, 92)
                endif
            elseif !razorScene.IsPlaying()
                sceneWaitTicks = 0
                ForceAllAdytumWarAliases()
                StopAdytumWarScenes(2)
                razorScene.Start()
            endif
        endif
    elseif aiTimerID == 93
        Scene gabrielSupSc = Game.GetFormFromFile(0x000D7700, "Vault13Chronicles.esp") as Scene
        Actor gabrielActT = Game.GetFormFromFile(0x000035D4, "Vault13Chronicles.esp") as Actor
        if Self.IsRunning() && gabrielSupSc != None && !bBladesArmed && Self.GetStage() < 40
            if Utility.IsInMenuMode() && sceneWaitTicks < 12
                sceneWaitTicks += 1
                StartTimer(0.35, 93)
            elseif !gabrielSupSc.IsPlaying() && !Utility.IsInMenuMode() && (gabrielActT == None || (!gabrielActT.IsInDialogueWithPlayer() && !gabrielActT.IsTalking()))
                sceneWaitTicks = 0
                ForceAllAdytumWarAliases()
                StopAdytumWarScenes(4)
                ForceQuestAlias(11, 0x000035D4)
                if gabrielActT != None
                    gabrielActT.AllowPCDialogue(True)
                endif
                gabrielSupSc.Start()
            endif
        endif
    elseif aiTimerID == 95
        Scene calebScene = Game.GetFormFromFile(0x000D7500, "Vault13Chronicles.esp") as Scene
        Actor calebAct = Game.GetFormFromFile(0x00003622, "Vault13Chronicles.esp") as Actor
        if Self.IsRunning() && calebScene != None && !bRegulatorsTurnedHostile && !bRegulatorsPeacefulSurrender && Self.GetStage() < 35
            if Utility.IsInMenuMode() || (calebAct != None && (calebAct.IsInDialogueWithPlayer() || calebAct.IsTalking()))
                if sceneWaitTicks < 4
                    sceneWaitTicks += 1
                    StartTimer(0.4, 95)
                endif
            elseif !calebScene.IsPlaying() && calebAct != None && !calebAct.IsDead() && !calebAct.IsInCombat()
                sceneWaitTicks = 0
                StopAdytumWarScenes(3)
                ForceQuestAlias(10, 0x00003622)
                calebAct.AllowPCDialogue(True)
                calebScene.Start()
            endif
        endif
    elseif aiTimerID == 94
        Scene calebStopT = Game.GetFormFromFile(0x000D7500, "Vault13Chronicles.esp") as Scene
        Actor calebAct94 = Game.GetFormFromFile(0x00003622, "Vault13Chronicles.esp") as Actor
        if calebStopT != None && calebStopT.IsPlaying()
            if calebAct94 != None && calebAct94.IsTalking() && sceneWaitTicks < 4
                sceneWaitTicks += 1
                StartTimer(0.5, 94)
                return
            endif
            calebStopT.Stop()
        endif
        TurnRegulatorsHostile()
    elseif aiTimerID == 97
        Scene calebScn97 = Game.GetFormFromFile(0x000D7500, "Vault13Chronicles.esp") as Scene
        Scene gabrielScn97 = Game.GetFormFromFile(0x000D7700, "Vault13Chronicles.esp") as Scene
        Actor calebAct97 = Game.GetFormFromFile(0x00003622, "Vault13Chronicles.esp") as Actor
        Actor gabrielAct97 = Game.GetFormFromFile(0x000035D4, "Vault13Chronicles.esp") as Actor
        bool busy97 = False
        if calebScn97 != None && calebScn97.IsPlaying()
            if calebAct97 != None && (calebAct97.IsTalking() || calebAct97.IsInDialogueWithPlayer())
                busy97 = True
            elseif bRegulatorsPeacefulSurrender || Self.GetStage() >= 35
                calebScn97.Stop()
            endif
        endif
        if gabrielScn97 != None && gabrielScn97.IsPlaying()
            if gabrielAct97 != None && (gabrielAct97.IsTalking() || gabrielAct97.IsInDialogueWithPlayer())
                busy97 = True
            elseif bBladesArmed || Self.GetStage() >= 35
                gabrielScn97.Stop()
            endif
        endif
        if busy97 && sceneWaitTicks < 5
            sceneWaitTicks += 1
            StartTimer(0.8, 97)
            return
        endif
        if bRegulatorsPeacefulSurrender || Self.GetStage() >= 35
            if calebScn97 == None || !calebScn97.IsPlaying()
                ClearQuestAlias(10)
            endif
        endif
        if bBladesArmed
            if gabrielScn97 == None || !gabrielScn97.IsPlaying()
                ClearQuestAlias(11)
            endif
        endif
        if Self.GetStage() >= 40 || Self.IsStageDone(40) || bRewardGranted
            if !IsAnyAdytumWarScenePlaying()
                ClearQuestAlias(0)
                ClearQuestAlias(1)
                ClearQuestAlias(9)
                ClearQuestAlias(10)
                ClearQuestAlias(11)
                if !Self.IsCompleted()
                    Self.CompleteQuest()
                endif
            else
                StartTimer(1.2, 97)
            endif
        endif
    elseif aiTimerID == 98
        RefreshAdytumWarLayout()
    endif
EndEvent

Event OnStageSet(int auiStageID, int auiItemID)
    BindAdytumWarListeners(False)
    Actor player = Game.GetPlayer()
    if auiStageID == 11
        if Self.GetStage() < 12 && !Self.IsCompleted()
            ForceQuestAlias(0, 0x00003621)
            if !IsObjectiveDisplayed(11)
                SetObjectiveDisplayed(11, True, False)
                Self.SetActive(True)
            endif
        endif
    elseif auiStageID == 12
        if IsObjectiveDisplayed(11)
            SetObjectiveCompleted(11, True)
            SetObjectiveDisplayed(11, False, False)
        endif
        ForceQuestAlias(0, 0x00003621)
        if !IsObjectiveDisplayed(12)
            SetObjectiveDisplayed(12, True, False)
            Self.SetActive(True)
        endif
    elseif auiStageID == 16 || auiStageID == 17
        if IsObjectiveDisplayed(11)
            SetObjectiveCompleted(11, True)
            SetObjectiveDisplayed(11, False, False)
        endif
        if IsObjectiveDisplayed(12)
            SetObjectiveCompleted(12, True)
            SetObjectiveDisplayed(12, False, False)
        endif
        if !bBladesArmed
            if auiStageID == 17
                Form capsGab = Game.GetFormFromFile(0x0000000F, "Fallout4.esm")
                if capsGab != None && player != None && player.GetItemCount(capsGab) >= 500
                    player.RemoveItem(capsGab, 500, False)
                endif
            endif
            GrantBladesWeapons()
        endif
        sceneWaitTicks = 0
        StartTimer(1.2, 97)
    elseif auiStageID == 26 || auiStageID == 27
        if !bRegulatorsPeacefulSurrender && !bRegulatorsTurnedHostile
            bRegulatorsPeacefulSurrender = True
            Form holoRem = Game.GetFormFromFile(0x00001560, "Vault13Chronicles.esp")
            if holoRem != None && player != None && player.GetItemCount(holoRem) > 0
                player.RemoveItem(holoRem, 1, True)
            endif
            Self.SetStage(35)
            sceneWaitTicks = 0
            StartTimer(1.2, 97)
            if auiStageID == 26
                Debug.Notification("[Persuasión] Desenmascarado ante todo Adytum, Caleb depone las armas y los Reguladores se rinden sin derramamiento de sangre.")
            else
                Debug.Notification("[Intimidación] Intimidado por tu presencia, Caleb suelta la escopeta y ordena a los Reguladores abandonar Adytum.")
            endif
        endif
    elseif auiStageID == 28
        if !bRegulatorsTurnedHostile
            sceneWaitTicks = 0
            StartTimer(0.35, 94)
        endif
    elseif auiStageID == 20
        if IsObjectiveDisplayed(11)
            SetObjectiveCompleted(11, True)
            SetObjectiveDisplayed(11, False, False)
        endif
        if IsObjectiveDisplayed(12)
            SetObjectiveCompleted(12, True)
            SetObjectiveDisplayed(12, False, False)
        endif
        ObjectReference mapMarker = Game.GetFormFromFile(0x00003420, "Vault13Chronicles.esp") as ObjectReference
        if mapMarker != None
            mapMarker.EnableNoWait()
            mapMarker.AddToMap(True)
        endif
        ForceQuestAlias(1, 0x00003624)
        if !IsObjectiveDisplayed(20)
            SetObjectiveDisplayed(20, True, False)
            Self.SetActive(True)
        endif
        if !bStg20Notified
            bStg20Notified = True
            Debug.Notification("Misión Secundaria: La Guerra Civil de Adytum — Habla con Razor y Los Espadas en el suburbio al este de Adytum.")
        endif
    elseif auiStageID == 25
        SetObjectiveCompleted(20, True)
        ForceQuestAlias(1, 0x00003621)
        if !IsObjectiveDisplayed(25)
            SetObjectiveDisplayed(25, True, False)
            Self.SetActive(True)
        elseif !bBladesArmed && !IsObjectiveDisplayed(26)
            Self.SetActive(True)
        endif
        if !bBladesArmed && !IsObjectiveDisplayed(26)
            SetObjectiveDisplayed(26, True, False)
        endif
        if !bStg25Notified
            bStg25Notified = True
            Debug.Notification("Razor te ha entregado el Holodisco de la verdad. Muéstraselo al Alcalde Zimmerman o pide armas a Gabriel.")
        endif
    elseif auiStageID == 30
        SetObjectiveCompleted(20, True)
        SetObjectiveCompleted(25, True)
        if IsObjectiveDisplayed(26) && !bBladesArmed
            SetObjectiveDisplayed(26, False, False)
        endif
        ForceAllAdytumWarAliases()
        if !IsObjectiveDisplayed(30)
            SetObjectiveDisplayed(30, True, False)
            Self.SetActive(True)
        endif
        if !bStg30Notified
            bStg30Notified = True
            Debug.Notification("¡Caleb y los Reguladores han sido desenmascarados! Derrótalos para liberar Adytum.")
        endif
        CheckRegulatorsDefeated()
    elseif auiStageID == 35
        SetObjectiveCompleted(20, True)
        SetObjectiveCompleted(25, True)
        SetObjectiveCompleted(30, True)
        ForceQuestAlias(1, 0x00003621)
        if !IsObjectiveDisplayed(35)
            SetObjectiveDisplayed(35, True, False)
            Self.SetActive(True)
        endif
        if !bStg35Notified
            bStg35Notified = True
            Debug.Notification("¡Los Reguladores han caído! Informa al Alcalde Zimmerman o a Razor de la liberación de Adytum.")
        endif
    elseif auiStageID == 40
        SetObjectiveCompleted(20, True)
        SetObjectiveCompleted(25, True)
        SetObjectiveCompleted(30, True)
        SetObjectiveCompleted(35, True)
        Self.CompleteAllObjectives()
        if !IsAnyAdytumWarScenePlaying()
            ClearQuestAlias(0)
            ClearQuestAlias(1)
            ClearQuestAlias(9)
            ClearQuestAlias(10)
            ClearQuestAlias(11)
        endif
        if !bRewardGranted
            bRewardGranted = True
            Form caps = Game.GetFormFromFile(0x0000000F, "Fallout4.esm")
            Form stim = Game.GetFormFromFile(0x00023736, "Fallout4.esm")
            if player != None
                if caps != None
                    player.AddItem(caps, 750, False)
                endif
                if stim != None
                    player.AddItem(stim, 4, False)
                endif
            endif
            Game.RewardPlayerXP(500)
            Debug.Notification("¡Misión completada: La Guerra Civil de Adytum! Adytum y Los Espadas se han unido en paz (+750 Chapas y +500 XP).")
        endif
        if !IsAnyAdytumWarScenePlaying() && !Self.IsCompleted()
            Self.CompleteQuest()
        elseif !Self.IsCompleted()
            sceneWaitTicks = 0
            StartTimer(1.2, 97)
        endif
    endif
EndEvent
