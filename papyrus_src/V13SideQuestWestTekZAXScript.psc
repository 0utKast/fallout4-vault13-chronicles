Scriptname V13SideQuestWestTekZAXScript extends Quest

bool bStg20Notified = False
bool bStg25Notified = False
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

Function ForceAllWTZAliases()
    if Self.IsCompleted() || Self.GetStage() >= 40 || Self.IsStageDone(40) || bReward40Granted
        return
    endif
    ForceWTZAlias(0, 0x00002830)
    ForceWTZAlias(1, 0x00002815)
    ForceWTZAlias(2, 0x00002831)
    ForceWTZAlias(3, 0x00002832)
    ForceWTZAlias(4, 0x00002835)
    ForceWTZAlias(5, 0x00003601)
    ForceWTZAlias(6, 0x00003005)
    ForceWTZAlias(7, 0x00002003)
    ForceWTZAlias(8, 0x00002101)
    ForceWTZAlias(9, 0x00002206)
    ForceWTZAlias(10, 0x00002820)
    ForceWTZAlias(11, 0x00002823)
EndFunction

Function ClearAllWTZAliases()
    int idx = 0
    while idx <= 11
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
    int[] wtRefs = new int[7]
    wtRefs[0] = 0x00002830 ; Aux Generator Console
    wtRefs[1] = 0x00002815 ; ZAX 1.2 Speaker
    wtRefs[2] = 0x00002831 ; Virology / Maxson Terminal
    wtRefs[3] = 0x00002832 ; ZAX Master Console
    wtRefs[4] = 0x00002835 ; High-Security Vault Container
    wtRefs[5] = 0x00002810 ; Fallen Sgt. Dennis Allen
    wtRefs[6] = 0x00003601 ; West Tek Crater Hatch
    int i = 0
    while i < 7
        ObjectReference r = Game.GetFormFromFile(wtRefs[i], "Vault13Chronicles.esp") as ObjectReference
        if r != None
            RegisterForRemoteEvent(r, "OnActivate")
        endif
        i += 1
    endwhile
    ObjectReference safeRef = Game.GetFormFromFile(0x00002835, "Vault13Chronicles.esp") as ObjectReference
    if safeRef != None
        RegisterForRemoteEvent(safeRef, "OnItemRemoved")
    endif
EndFunction

Function CompleteWTZObjective(int aiObjID)
    Self.SetObjectiveCompleted(aiObjID, True)
    if Self.IsObjectiveDisplayed(aiObjID)
        Self.SetObjectiveDisplayed(aiObjID, False, False)
    endif
EndFunction

Function SyncFromGlowState(bool abAllowStart = False)
    V13SideQuestGlowScript glowS = Game.GetFormFromFile(0x00013000, "Vault13Chronicles.esp") as V13SideQuestGlowScript
    Quest glowQ = glowS as Quest
    Actor player = Game.GetPlayer()
    Cell westTekCell = Game.GetFormFromFile(0x00002800, "Vault13Chronicles.esp") as Cell
    bool inWestTek = (player != None && westTekCell != None && player.GetParentCell() == westTekCell)

    bool pwr = (glowS != None && glowS.IsWestTekPowerRestored())
    bool logs = (glowS != None && glowS.AreFEVLogsDownloaded())
    bool conv = (glowS != None && glowS.IsZAXConversed())
    bool vlt = (glowS != None && glowS.IsZAXVaultUnlocked())

    if !vlt
        ObjectReference zaxSafeChk = Game.GetFormFromFile(0x00002835, "Vault13Chronicles.esp") as ObjectReference
        if zaxSafeChk != None && !zaxSafeChk.IsLocked() && !zaxSafeChk.IsDisabled()
            vlt = True
        endif
    endif

    if vlt && !bVaultLootChecked
        ObjectReference zaxSafe = Game.GetFormFromFile(0x00002835, "Vault13Chronicles.esp") as ObjectReference
        Form plasmaGun = Game.GetFormFromFile(0x00100AE9, "Fallout4.esm")
        if zaxSafe != None && !zaxSafe.IsLocked() && plasmaGun != None && zaxSafe.GetItemCount(plasmaGun) == 0
            bVaultLootChecked = True
        endif
    endif

    bool glowStartedWT = (glowQ != None && (glowQ.IsCompleted() || glowQ.GetStage() >= 22 || glowQ.IsStageDone(22) || glowQ.IsStageDone(25) || glowQ.IsStageDone(40)))
    if abAllowStart || inWestTek || glowStartedWT || pwr || logs || conv || vlt
        bZaxQuestStarted = True
    endif

    if !bZaxQuestStarted && Self.GetStage() < 20
        return
    endif

    if Self.IsCompleted() || Self.GetStage() >= 40 || Self.IsStageDone(40) || bReward40Granted
        CompleteWTZObjective(20)
        CompleteWTZObjective(25)
        CompleteWTZObjective(26)
        CompleteWTZObjective(30)
        CompleteWTZObjective(35)
        Self.CompleteAllObjectives()
        ClearAllWTZAliases()
        if !Self.IsCompleted()
            Self.CompleteQuest()
        endif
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
        CompleteWTZObjective(20)
        CompleteWTZObjective(25)
        if logs
            CompleteWTZObjective(26)
        endif
        CompleteWTZObjective(30)
        if !Self.IsObjectiveDisplayed(35)
            Self.SetObjectiveDisplayed(35, True, False)
            Self.SetActive(True)
        endif
        return
    endif

    if pwr && conv
        if Self.GetStage() < 30
            Self.SetStage(30)
        endif
        CompleteWTZObjective(20)
        CompleteWTZObjective(25)
        if logs
            CompleteWTZObjective(26)
        elseif !Self.IsObjectiveDisplayed(26)
            Self.SetObjectiveDisplayed(26, True, False)
        endif
        if !Self.IsObjectiveDisplayed(30)
            Self.SetObjectiveDisplayed(30, True, False)
            Self.SetActive(True)
        endif
        return
    endif

    if pwr
        if Self.GetStage() < 25
            Self.SetStage(25)
        endif
        CompleteWTZObjective(20)
        if logs
            CompleteWTZObjective(26)
        elseif !Self.IsObjectiveDisplayed(26)
            Self.SetObjectiveDisplayed(26, True, False)
        endif
        if !Self.IsObjectiveDisplayed(25)
            Self.SetObjectiveDisplayed(25, True, False)
            Self.SetActive(True)
        endif
        return
    endif

    if Self.GetStage() < 20
        Self.SetStage(20)
    endif
    if !Self.IsObjectiveDisplayed(20)
        Self.SetObjectiveDisplayed(20, True, False)
        if inWestTek
            Self.SetActive(True)
        endif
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
    StartTimer(2.0, 201)
EndEvent

Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
    BindWTZListeners()
    SyncFromGlowState(False)
    StartTimer(1.5, 201)
EndEvent

Event ObjectReference.OnItemRemoved(ObjectReference akSender, Form akBaseItem, int aiItemCount, ObjectReference akItemReference, ObjectReference akDestContainer)
    ObjectReference safeRef = Game.GetFormFromFile(0x00002835, "Vault13Chronicles.esp") as ObjectReference
    if safeRef != None && akSender == safeRef && !safeRef.IsLocked()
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
    ObjectReference zaxSpk = Game.GetFormFromFile(0x00002815, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference viroTerm = Game.GetFormFromFile(0x00002831, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference zaxMaster = Game.GetFormFromFile(0x00002832, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference zaxSafe = Game.GetFormFromFile(0x00002835, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference allenRef = Game.GetFormFromFile(0x00002810, "Vault13Chronicles.esp") as ObjectReference

    if (craterDoor != None && akSender == craterDoor) || (auxGen != None && akSender == auxGen) || (zaxSpk != None && akSender == zaxSpk) || (viroTerm != None && akSender == viroTerm) || (zaxMaster != None && akSender == zaxMaster) || (allenRef != None && akSender == allenRef)
        SyncFromGlowState(True)
        StartTimer(1.5, 201)
    elseif zaxSafe != None && akSender == zaxSafe
        if !zaxSafe.IsLocked()
            StartTimer(1.0, 202)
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
        ObjectReference zaxSafe = Game.GetFormFromFile(0x00002835, "Vault13Chronicles.esp") as ObjectReference
        if zaxSafe != None && !zaxSafe.IsLocked()
            bVaultLootChecked = True
            SyncFromGlowState(True)
        endif
    endif
EndEvent

Event OnStageSet(int auiStageID, int auiItemID)
    ForceAllWTZAliases()
    if auiStageID == 20
        if !bStg20Notified
            bStg20Notified = True
            Debug.Notification("Misión Secundaria: El Legado de West Tek y la IA ZAX 1.2 — Restaura el Generador Auxiliar del ala norte.")
        endif
        if !Self.IsObjectiveDisplayed(20)
            Self.SetObjectiveDisplayed(20, True, False)
        endif
    elseif auiStageID == 25
        CompleteWTZObjective(20)
        if !bStg25Notified
            bStg25Notified = True
            Debug.Notification("ZAX 1.2 en línea — Activa el módulo de voz de ZAX 1.2 y descarga los archivos del Proyecto VEF en Virología.")
        endif
        if !Self.IsObjectiveDisplayed(25)
            Self.SetObjectiveDisplayed(25, True, False)
        endif
    elseif auiStageID == 30
        CompleteWTZObjective(20)
        CompleteWTZObjective(25)
        if !bStg30Notified
            bStg30Notified = True
            Debug.Notification("Consola Maestra de ZAX 1.2 — Rétale al ajedrez o anula la seguridad para abrir el Arcón Acorazado.")
        endif
        if !Self.IsObjectiveDisplayed(30)
            Self.SetObjectiveDisplayed(30, True, False)
        endif
    elseif auiStageID == 35
        CompleteWTZObjective(20)
        CompleteWTZObjective(25)
        CompleteWTZObjective(30)
        if !bStg35Notified
            bStg35Notified = True
            Debug.Notification("Arcón Acorazado de West Tek desbloqueado — Recoge tu recompensa experimental.")
        endif
        if !Self.IsObjectiveDisplayed(35)
            Self.SetObjectiveDisplayed(35, True, False)
        endif
    elseif auiStageID == 40
        CompleteWTZObjective(20)
        CompleteWTZObjective(25)
        CompleteWTZObjective(26)
        CompleteWTZObjective(30)
        CompleteWTZObjective(35)
        if !bReward40Granted
            bReward40Granted = True
            Game.RewardPlayerXP(250, False)
            Debug.Notification("¡Misión completada: El Legado de West Tek y la IA ZAX 1.2! (+250 XP)")
        endif
        Self.CompleteAllObjectives()
        ClearAllWTZAliases()
        if !Self.IsCompleted()
            Self.CompleteQuest()
        endif
    endif
EndEvent
