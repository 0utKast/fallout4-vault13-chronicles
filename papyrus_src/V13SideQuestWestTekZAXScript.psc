Scriptname V13SideQuestWestTekZAXScript extends Quest

bool bStg15Notified = False
bool bStg20Notified = False
bool bStg25Notified = False
bool bStg27Notified = False
bool bStg30Notified = False
bool bStg35Notified = False
bool bReward40Granted = False
bool bVaultLootChecked = False
bool bZaxQuestStarted = False

Function ForceWTZAlias(int aiAliasID, int aiFormID)
    ObjectReference targetRef = Game.GetFormFromFile(aiFormID, "Vault13Chronicles.esp") as ObjectReference
    ReferenceAlias al = Self.GetAlias(aiAliasID) as ReferenceAlias
    if al != None && targetRef != None
        if al.GetReference() != targetRef
            al.ForceRefTo(targetRef)
        endif
    endif
EndFunction

Function ClearWTZAlias(int aiAliasID)
    ReferenceAlias al = Self.GetAlias(aiAliasID) as ReferenceAlias
    if al != None && al.GetReference() != None
        al.Clear()
    endif
EndFunction

ObjectReference Function GetTargetZAXSafe()
    V13SideQuestGlowScript glowS = Game.GetFormFromFile(0x00013000, "Vault13Chronicles.esp") as V13SideQuestGlowScript
    if glowS != None
        ObjectReference activeSafe = glowS.GetActiveZAXVaultSafe()
        if activeSafe != None
            return activeSafe
        endif
    endif
    ObjectReference newSafe = Game.GetFormFromFile(0x0000283B, "Vault13Chronicles.esp") as ObjectReference
    if newSafe != None
        return newSafe
    endif
    return Game.GetFormFromFile(0x00002835, "Vault13Chronicles.esp") as ObjectReference
EndFunction

Function ReactivateGlowIfInWestTek()
    Actor player = Game.GetPlayer()
    Cell westTekCell = Game.GetFormFromFile(0x00002800, "Vault13Chronicles.esp") as Cell
    if player == None || westTekCell == None || player.GetParentCell() != westTekCell
        return
    endif
    Quest glowQ = Game.GetFormFromFile(0x00013000, "Vault13Chronicles.esp") as Quest
    if glowQ != None && glowQ.IsRunning() && !glowQ.IsCompleted() && glowQ.GetStage() >= 20 && glowQ.GetStage() < 40
        glowQ.SetActive(True)
    endif
EndFunction

Function ForceAllWTZAliases()
    if Self.IsCompleted() || Self.GetStage() >= 40 || Self.IsStageDone(40) || bReward40Granted
        return
    endif
    V13SideQuestGlowScript glowS = Game.GetFormFromFile(0x00013000, "Vault13Chronicles.esp") as V13SideQuestGlowScript
    ObjectReference activeAux = None
    if glowS != None
        activeAux = glowS.GetActiveAuxGenTerminal()
    endif
    if activeAux == None
        activeAux = Game.GetFormFromFile(0x0000283A, "Vault13Chronicles.esp") as ObjectReference
    endif
    if activeAux == None
        activeAux = Game.GetFormFromFile(0x00002830, "Vault13Chronicles.esp") as ObjectReference
    endif
    ReferenceAlias al0 = Self.GetAlias(0) as ReferenceAlias
    if al0 != None && activeAux != None && al0.GetReference() != activeAux
        al0.ForceRefTo(activeAux)
    endif
    ForceWTZAlias(1, 0x00002815)
    ForceWTZAlias(2, 0x00002831)
    ForceWTZAlias(3, 0x00002832)
    ObjectReference activeSafe = GetTargetZAXSafe()
    ReferenceAlias al4 = Self.GetAlias(4) as ReferenceAlias
    if al4 != None && activeSafe != None && al4.GetReference() != activeSafe
        al4.ForceRefTo(activeSafe)
    endif
    ForceWTZAlias(5, 0x00003601)
    ForceWTZAlias(6, 0x00003005)
    ForceWTZAlias(7, 0x00002003)
    ForceWTZAlias(8, 0x00002101)
    ForceWTZAlias(9, 0x00002206)
    ForceWTZAlias(10, 0x00002820)
    ForceWTZAlias(11, 0x00002823)
    ForceWTZAlias(12, 0x00002838)
EndFunction

Function ClearAllWTZAliases()
    int idx = 0
    while idx <= 12
        ClearWTZAlias(idx)
        idx += 1
    endwhile
EndFunction

Function BindWTZListeners()
    Actor player = Game.GetPlayer()
    if player != None
        RegisterForRemoteEvent(player, "OnPlayerLoadGame")
        RegisterForRemoteEvent(player, "OnLocationChange")
    endif
    int[] wtRefs = new int[9]
    wtRefs[0] = 0x0000283A ; Aux Generator Console
    wtRefs[1] = 0x00002815 ; ZAX 1.2 Speaker
    wtRefs[2] = 0x00002831 ; Virology / Maxson Terminal
    wtRefs[3] = 0x00002832 ; ZAX Master Console
    wtRefs[4] = 0x00002835 ; Legacy High-Security Vault Safe
    wtRefs[5] = 0x00002810 ; Fallen Sgt. Dennis Allen
    wtRefs[6] = 0x00003601 ; West Tek Crater Hatch
    wtRefs[7] = 0x00002838 ; Experimental Vault Chamber Door
    wtRefs[8] = 0x0000283B ; Virgin High-Security Vault Safe
    int i = 0
    while i < 9
        ObjectReference r = Game.GetFormFromFile(wtRefs[i], "Vault13Chronicles.esp") as ObjectReference
        if r != None
            RegisterForRemoteEvent(r, "OnActivate")
        endif
        i += 1
    endwhile
    V13SideQuestGlowScript glowS = Game.GetFormFromFile(0x00013000, "Vault13Chronicles.esp") as V13SideQuestGlowScript
    if glowS != None
        ObjectReference activeAux = glowS.GetActiveAuxGenTerminal()
        if activeAux != None
            RegisterForRemoteEvent(activeAux, "OnActivate")
        endif
    endif
    Self.RemoveAllInventoryEventFilters()
    Form protoWeapFlt = Game.GetFormFromFile(0x00001580, "Vault13Chronicles.esp")
    if protoWeapFlt != None
        Self.AddInventoryEventFilter(protoWeapFlt)
    endif
    Form vaultHoloFlt = Game.GetFormFromFile(0x00001523, "Vault13Chronicles.esp")
    if vaultHoloFlt != None
        Self.AddInventoryEventFilter(vaultHoloFlt)
    endif
    int[] fo4SafeItems = new int[7]
    fo4SafeItems[0] = 0x00100AE9 ; PlasmaGun
    fo4SafeItems[1] = 0x0001DBB7 ; AmmoPlasmaCartridge
    fo4SafeItems[2] = 0x000C1897 ; AmmoFusionCell
    fo4SafeItems[3] = 0x00075FE4 ; AmmoFusionCore
    fo4SafeItems[4] = 0x00023742 ; RadX
    fo4SafeItems[5] = 0x00024057 ; RadAway
    fo4SafeItems[6] = 0x0000000F ; Caps001
    int fi = 0
    while fi < 7
        Form safeItemFlt = Game.GetFormFromFile(fo4SafeItems[fi], "Fallout4.esm")
        if safeItemFlt != None
            Self.AddInventoryEventFilter(safeItemFlt)
        endif
        fi += 1
    endwhile
    ObjectReference safeRef = GetTargetZAXSafe()
    if safeRef != None
        RegisterForRemoteEvent(safeRef, "OnActivate")
        RegisterForRemoteEvent(safeRef, "OnItemRemoved")
    endif
    ObjectReference oldSafeRef = Game.GetFormFromFile(0x00002835, "Vault13Chronicles.esp") as ObjectReference
    if oldSafeRef != None && oldSafeRef != safeRef
        RegisterForRemoteEvent(oldSafeRef, "OnItemRemoved")
    endif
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
EndFunction

Function CompleteWTZObjective(int aiObjID)
    Self.SetObjectiveCompleted(aiObjID, True)
    if Self.IsObjectiveDisplayed(aiObjID)
        Self.SetObjectiveDisplayed(aiObjID, False, False)
    endif
EndFunction

Function EnsureActiveInWestTek(bool abInWestTek)
    if abInWestTek && !Self.IsCompleted()
        Self.SetActive(True)
    endif
EndFunction

Function SyncFromGlowState(bool abAllowStart = False)
    V13SideQuestGlowScript glowS = Game.GetFormFromFile(0x00013000, "Vault13Chronicles.esp") as V13SideQuestGlowScript
    Quest glowQ = glowS as Quest
    Quest act3Q = Game.GetFormFromFile(0x00006002, "Vault13Chronicles.esp") as Quest
    Actor player = Game.GetPlayer()
    Cell westTekCell = Game.GetFormFromFile(0x00002800, "Vault13Chronicles.esp") as Cell
    bool inWestTek = (player != None && westTekCell != None && player.GetParentCell() == westTekCell)

    bool pwr = (glowS != None && glowS.IsWestTekPowerRestored())
    bool logs = (glowS != None && glowS.AreFEVLogsDownloaded())
    bool uplink = (glowS != None && glowS.IsZAXUplinkAuthorized())
    bool conv = (glowS != None && glowS.IsZAXConversed())
    bool vlt = (glowS != None && glowS.IsZAXVaultUnlocked())
    if conv
        uplink = True
    endif

    if !vlt
        ObjectReference zaxSafeChk = GetTargetZAXSafe()
        if zaxSafeChk != None && !zaxSafeChk.IsLocked() && !zaxSafeChk.IsDisabled()
            vlt = True
        endif
    endif

    if vlt && !bVaultLootChecked
        ObjectReference zaxSafe = GetTargetZAXSafe()
        Form protoWeap = Game.GetFormFromFile(0x00001580, "Vault13Chronicles.esp")
        Form plasmaGun = Game.GetFormFromFile(0x00100AE9, "Fallout4.esm")
        if zaxSafe != None && !zaxSafe.IsLocked()
            if (protoWeap != None && player != None && player.GetItemCount(protoWeap) > 0) || (protoWeap != None && plasmaGun != None && zaxSafe.GetItemCount(protoWeap) == 0 && zaxSafe.GetItemCount(plasmaGun) == 0)
                bVaultLootChecked = True
            endif
        endif
    endif

    bool glowStartedWT = (glowQ != None && (glowQ.IsCompleted() || glowQ.GetStage() >= 20 || glowQ.IsStageDone(20) || glowQ.IsStageDone(22) || glowQ.IsStageDone(25) || glowQ.IsStageDone(40)))
    bool act3Started = (act3Q != None && (act3Q.IsCompleted() || act3Q.GetStage() >= 20))
    if abAllowStart || inWestTek || glowStartedWT || act3Started || pwr || logs || uplink || conv || vlt
        bZaxQuestStarted = True
    endif

    if !bZaxQuestStarted && Self.GetStage() < 15
        return
    endif

    ; CRITICAL: Existing savegames do not auto-start newly added StartGameEnabled quests unless Quest.Start() is invoked explicitly.
    if !Self.IsRunning() && !Self.IsCompleted() && !bReward40Granted
        Self.Start()
        BindWTZListeners()
    endif

    if Self.IsCompleted() || Self.GetStage() >= 40 || Self.IsStageDone(40) || bReward40Granted
        CompleteWTZObjective(15)
        CompleteWTZObjective(20)
        CompleteWTZObjective(25)
        CompleteWTZObjective(26)
        CompleteWTZObjective(27)
        CompleteWTZObjective(30)
        CompleteWTZObjective(35)
        Self.CompleteAllObjectives()
        ClearAllWTZAliases()
        if !Self.IsCompleted()
            Self.CompleteQuest()
        endif
        ReactivateGlowIfInWestTek()
        return
    endif

    ForceAllWTZAliases()

    if vlt && bVaultLootChecked
        if Self.GetStage() < 40
            Self.SetStage(40)
        endif
        return
    endif

    if vlt
        if Self.GetStage() < 35
            Self.SetStage(35)
        endif
        CompleteWTZObjective(15)
        CompleteWTZObjective(20)
        CompleteWTZObjective(25)
        if logs
            CompleteWTZObjective(26)
        endif
        CompleteWTZObjective(27)
        CompleteWTZObjective(30)
        if !Self.IsObjectiveDisplayed(35)
            Self.SetObjectiveDisplayed(35, True, False)
        endif
        EnsureActiveInWestTek(inWestTek || abAllowStart)
        return
    endif

    if pwr && conv
        if Self.GetStage() < 30
            Self.SetStage(30)
        endif
        CompleteWTZObjective(15)
        CompleteWTZObjective(20)
        CompleteWTZObjective(25)
        if logs
            CompleteWTZObjective(26)
        elseif !Self.IsObjectiveDisplayed(26)
            Self.SetObjectiveDisplayed(26, True, False)
        endif
        CompleteWTZObjective(27)
        if !Self.IsObjectiveDisplayed(30)
            Self.SetObjectiveDisplayed(30, True, False)
        endif
        EnsureActiveInWestTek(inWestTek || abAllowStart)
        return
    endif

    if pwr && uplink
        if Self.GetStage() < 27
            Self.SetStage(27)
        endif
        CompleteWTZObjective(15)
        CompleteWTZObjective(20)
        CompleteWTZObjective(25)
        if logs
            CompleteWTZObjective(26)
        elseif !Self.IsObjectiveDisplayed(26)
            Self.SetObjectiveDisplayed(26, True, False)
        endif
        if !Self.IsObjectiveDisplayed(27)
            Self.SetObjectiveDisplayed(27, True, False)
        endif
        EnsureActiveInWestTek(inWestTek || abAllowStart)
        return
    endif

    if pwr
        if Self.GetStage() < 25
            Self.SetStage(25)
        endif
        CompleteWTZObjective(15)
        CompleteWTZObjective(20)
        if logs
            CompleteWTZObjective(26)
        elseif !Self.IsObjectiveDisplayed(26)
            Self.SetObjectiveDisplayed(26, True, False)
        endif
        if !Self.IsObjectiveDisplayed(25)
            Self.SetObjectiveDisplayed(25, True, False)
        endif
        EnsureActiveInWestTek(inWestTek || abAllowStart)
        return
    endif

    if inWestTek || abAllowStart
        if Self.GetStage() < 20
            Self.SetStage(20)
        endif
        CompleteWTZObjective(15)
        if !Self.IsObjectiveDisplayed(20)
            Self.SetObjectiveDisplayed(20, True, False)
        endif
        EnsureActiveInWestTek(True)
        return
    endif

    if Self.GetStage() < 15
        Self.SetStage(15)
    endif
    if !Self.IsObjectiveDisplayed(15)
        Self.SetObjectiveDisplayed(15, True, False)
    endif
EndFunction

Event OnInit()
    BindWTZListeners()
    StartTimer(2.0, 201)
EndEvent

Event OnQuestInit()
    BindWTZListeners()
    StartTimer(2.0, 201)
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    BindWTZListeners()
    StartTimer(1.5, 201)
EndEvent

Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
    BindWTZListeners()
    SyncFromGlowState(False)
    StartTimer(1.0, 201)
EndEvent

Event Terminal.OnMenuItemRun(Terminal akSender, int auiMenuItemID, ObjectReference akTerminalRef)
    SyncFromGlowState(True)
    StartTimer(0.5, 201)
EndEvent

Event ObjectReference.OnItemRemoved(ObjectReference akSender, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akDestContainer)
    ObjectReference safeRef = GetTargetZAXSafe()
    ObjectReference oldSafeRef = Game.GetFormFromFile(0x00002835, "Vault13Chronicles.esp") as ObjectReference
    if (safeRef != None && akSender == safeRef && !safeRef.IsLocked()) || (oldSafeRef != None && akSender == oldSafeRef && !oldSafeRef.IsLocked())
        bVaultLootChecked = True
        SyncFromGlowState(True)
    endif
EndEvent

Event ObjectReference.OnActivate(ObjectReference akSender, ObjectReference akActionRef)
    if akActionRef != Game.GetPlayer()
        return
    endif
    ObjectReference craterDoor = Game.GetFormFromFile(0x00003601, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference auxGen = Game.GetFormFromFile(0x00002830, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference auxGenNew = Game.GetFormFromFile(0x0000283A, "Vault13Chronicles.esp") as ObjectReference
    V13SideQuestGlowScript glowS = Game.GetFormFromFile(0x00013000, "Vault13Chronicles.esp") as V13SideQuestGlowScript
    ObjectReference auxGenActive = None
    if glowS != None
        auxGenActive = glowS.GetActiveAuxGenTerminal()
    endif
    ObjectReference zaxSpk = Game.GetFormFromFile(0x00002815, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference viroTerm = Game.GetFormFromFile(0x00002831, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference zaxMaster = Game.GetFormFromFile(0x00002832, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference zaxSafe = GetTargetZAXSafe()
    ObjectReference oldZaxSafe = Game.GetFormFromFile(0x00002835, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference vaultDoor = Game.GetFormFromFile(0x00002838, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference allenRef = Game.GetFormFromFile(0x00002810, "Vault13Chronicles.esp") as ObjectReference

    if (craterDoor != None && akSender == craterDoor) || (auxGenNew != None && akSender == auxGenNew) || (auxGenActive != None && akSender == auxGenActive) || (auxGen != None && akSender == auxGen) || (zaxSpk != None && akSender == zaxSpk) || (viroTerm != None && akSender == viroTerm) || (zaxMaster != None && akSender == zaxMaster) || (vaultDoor != None && akSender == vaultDoor) || (allenRef != None && akSender == allenRef)
        SyncFromGlowState(True)
        StartTimer(1.0, 201)
    elseif (zaxSafe != None && akSender == zaxSafe) || (oldZaxSafe != None && akSender == oldZaxSafe)
        if !akSender.IsLocked()
            StartTimer(0.8, 202)
        else
            SyncFromGlowState(True)
        endif
    endif
EndEvent

Event OnTimer(int aiTimerID)
    if aiTimerID == 201
        SyncFromGlowState(False)
    elseif aiTimerID == 202
        if Utility.IsInMenuMode()
            StartTimer(0.5, 202)
            return
        endif
        ObjectReference zaxSafe = GetTargetZAXSafe()
        if zaxSafe != None && !zaxSafe.IsLocked()
            bVaultLootChecked = True
            SyncFromGlowState(True)
        endif
    endif
EndEvent

Event OnStageSet(int auiStageID, int auiItemID)
    ForceAllWTZAliases()
    if auiStageID == 15
        if !bStg15Notified
            bStg15Notified = True
            Debug.Notification("Misión Secundaria: El Legado de West Tek y la IA ZAX 1.2 — Desciende al complejo subterráneo de El Resplandor.")
        endif
        if !Self.IsObjectiveDisplayed(15)
            Self.SetObjectiveDisplayed(15, True, False)
        endif
    elseif auiStageID == 20
        CompleteWTZObjective(15)
        if !bStg20Notified
            bStg20Notified = True
            Debug.Notification("El Legado de West Tek — Restaura la energía en el Generador Auxiliar del laboratorio norte.")
        endif
        if !Self.IsObjectiveDisplayed(20)
            Self.SetObjectiveDisplayed(20, True, False)
        endif
        Self.SetActive(True)
    elseif auiStageID == 25
        CompleteWTZObjective(15)
        CompleteWTZObjective(20)
        if !bStg25Notified
            bStg25Notified = True
            Debug.Notification("ZAX 1.2 con energía al 100% — Enlaza su módulo de voz en la Consola Maestra y consulta Virología.")
        endif
        if !Self.IsObjectiveDisplayed(25)
            Self.SetObjectiveDisplayed(25, True, False)
        endif
        Self.SetActive(True)
    elseif auiStageID == 27
        CompleteWTZObjective(15)
        CompleteWTZObjective(20)
        CompleteWTZObjective(25)
        if !bStg27Notified
            bStg27Notified = True
            Debug.Notification("Enlace de ZAX 1.2 autorizado — Conversa con la supercomputadora sobre el Proyecto VEF y el Maestro.")
        endif
        if !Self.IsObjectiveDisplayed(27)
            Self.SetObjectiveDisplayed(27, True, False)
        endif
        Self.SetActive(True)
    elseif auiStageID == 30
        CompleteWTZObjective(15)
        CompleteWTZObjective(20)
        CompleteWTZObjective(25)
        CompleteWTZObjective(27)
        if !bStg30Notified
            bStg30Notified = True
            Debug.Notification("Consola Maestra de ZAX 1.2 — Rétale al ajedrez o anula la seguridad para abrir la Cámara Acorazada Experimental.")
        endif
        if !Self.IsObjectiveDisplayed(30)
            Self.SetObjectiveDisplayed(30, True, False)
        endif
        Self.SetActive(True)
    elseif auiStageID == 35
        CompleteWTZObjective(15)
        CompleteWTZObjective(20)
        CompleteWTZObjective(25)
        CompleteWTZObjective(27)
        CompleteWTZObjective(30)
        if !bStg35Notified
            bStg35Notified = True
            Debug.Notification("¡Cámara Acorazada Experimental abierta! Sube a la galería acristalada y recoge los prototipos de West Tek.")
        endif
        if !Self.IsObjectiveDisplayed(35)
            Self.SetObjectiveDisplayed(35, True, False)
        endif
        Self.SetActive(True)
    elseif auiStageID == 40
        CompleteWTZObjective(15)
        CompleteWTZObjective(20)
        CompleteWTZObjective(25)
        CompleteWTZObjective(26)
        CompleteWTZObjective(27)
        CompleteWTZObjective(30)
        CompleteWTZObjective(35)
        if !bReward40Granted
            bReward40Granted = True
            Game.RewardPlayerXP(350, False)
            Debug.Notification("¡Misión completada: El Legado de West Tek y la IA ZAX 1.2! (+350 XP)")
        endif
        Self.CompleteAllObjectives()
        ClearAllWTZAliases()
        if !Self.IsCompleted()
            Self.CompleteQuest()
        endif
        ReactivateGlowIfInWestTek()
    endif
EndEvent
