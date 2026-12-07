Scriptname V13Act1QuestScript extends Quest

int hitCounter = 0
bool introShown = false
bool rewardsGiven = false
bool suitGiven = false
bool bunkerVisited = false
bool portalActivated = false
bool portalMenuClicked = false
bool mapMarkerShown = false
bool mapMarkerFastTravelEnabled = false
bool v13CorridorPopulated = false
bool v15BannerShown = false
bool v15CellRefreshed = false
bool exteriorInitialized = false
bool v15StateInitialized = false
int lastSpokenResidentIdx = -1
int longMonologueResidentIdx = -1
int playerStoppedTicks = 0
bool isPlayingLongMonologue = false
bool isPlayingShortHelo = false
int pendingActivateResidentIdx = -1
int silencedResidentIdx = -1
bool residentTimerActive = false
bool v15BarracksTermLockApplied = false
bool v15BarracksDoorsOpened = false
bool hydroCoreAnalyzedInTerm = false
bool hydroCoreWalkActive = false
int hydroCoreWalkStep = 0
bool worldMap2161Synced = false
bool worldMapSyncInProgress = false
bool visitedV13 = false
bool visitedShadyPass = false
bool visitedV15 = false
bool visitedNecroSub = false
bool visitedHallDead = false
bool visitedNecroSewers = false
bool visitedV12Watershed = false
bool visitedLostHills = false
bool visitedMariposa = false
bool visitedCathedral = false
bool visitedWestTek = false
bool lostHillsMasterLockInitialized = false
bool bApplyingAct1Stage = false
int lastAppliedAct1Stage = 0
bool lastAppliedPortalClicked = false
bool lastAppliedLeftV13 = false
bool introCheckBusy = false
bool bAnalyzingHydroCore = false
bool bMenuReturnBusy = false
bool v15ArmoryUnlocked = false
bool v15CmdUnlocked = false
bool bVault15KhansHostile = true
bool bVault15KhansTruce = false
bool bGarlMenuBusy = false
bool californiaCoordsSyncedOnce = false
bool bEdCorpseRagdollFixedV11 = false

Function SilenceResidentActor(Actor akRes)
    if akRes == None
        return
    endif
    Topic stopTopic = Game.GetFormFromFile(0x00004003, "Vault13Chronicles.esp") as Topic
    if stopTopic != None
        akRes.Say(stopTopic, None, false, None)
    endif
EndFunction

Function PlayResidentFullMonologue(Actor akRes, int aiResIdx)
    Actor player = Game.GetPlayer()
    if akRes == None || player == None || IsJacorenInDialogueOrScene()
        return
    endif
    Quest q2 = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as Quest
    Quest q3 = Game.GetFormFromFile(0x00006002, "Vault13Chronicles.esp") as Quest
    int q2Stg = 0
    if q2 != None
        q2Stg = q2.GetStage()
    endif
    int q3Stg = 0
    if q3 != None
        q3Stg = q3.GetStage()
    endif

    if aiResIdx == 3 && q2Stg >= 15 && q2Stg < 20
        return
    endif

    int oIdx = 0
    while oIdx < 8
        if oIdx != aiResIdx
            if !(oIdx == 3 && q2Stg >= 15 && q2Stg < 20)
                Actor oAct = Game.GetFormFromFile(0x00002150 + oIdx, "Vault13Chronicles.esp") as Actor
                if oAct != None && oAct.IsTalking()
                    SilenceResidentActor(oAct)
                endif
            endif
        endif
        oIdx += 1
    endwhile

    Topic fullTopic = None
    if (aiResIdx == 0 || aiResIdx == 2 || aiResIdx == 3) && q2Stg >= 15 && q3Stg < 20
        fullTopic = Game.GetFormFromFile(0x00005001, "Vault13Chronicles.esp") as Topic
    else
        fullTopic = Game.GetFormFromFile(0x00004001, "Vault13Chronicles.esp") as Topic
    endif

    if fullTopic != None
        lastSpokenResidentIdx = aiResIdx
        longMonologueResidentIdx = aiResIdx
        isPlayingLongMonologue = true
        isPlayingShortHelo = false
        playerStoppedTicks = 10
        akRes.SetLookAt(player, false)
        akRes.Say(fullTopic, None, false, player)
    endif
EndFunction

Function UpdateVault13ResidentMonologues()
    Actor player = Game.GetPlayer()
    Cell v13Cell = Game.GetFormFromFile(0x00002100, "Vault13Chronicles.esp") as Cell
    if player == None || v13Cell == None || player.GetParentCell() != v13Cell
        lastSpokenResidentIdx = -1
        longMonologueResidentIdx = -1
        playerStoppedTicks = 0
        isPlayingLongMonologue = false
        isPlayingShortHelo = false
        silencedResidentIdx = -1
        return
    endif

    Quest q2 = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as Quest
    Quest q3 = Game.GetFormFromFile(0x00006002, "Vault13Chronicles.esp") as Quest
    int q2Stg = 0
    if q2 != None
        q2Stg = q2.GetStage()
    endif
    int q3Stg = 0
    if q3 != None
        q3Stg = q3.GetStage()
    endif

    if IsJacorenInDialogueOrScene()
        Scene theresaSceneCheck = Game.GetFormFromFile(0x00005104, "Vault13Chronicles.esp") as Scene
        Actor theresaCheck = Game.GetFormFromFile(0x00002153, "Vault13Chronicles.esp") as Actor
        bool theresaActive = (theresaSceneCheck != None && theresaSceneCheck.IsPlaying()) || (theresaCheck != None && theresaCheck.IsInDialogueWithPlayer())
        int sIdx = 0
        while sIdx < 8
            if !(theresaActive && sIdx == 3)
                Actor sAct = Game.GetFormFromFile(0x00002150 + sIdx, "Vault13Chronicles.esp") as Actor
                if sAct != None && sAct.IsTalking() && !sAct.IsInDialogueWithPlayer()
                    SilenceResidentActor(sAct)
                endif
            endif
            sIdx += 1
        endwhile
        isPlayingLongMonologue = false
        isPlayingShortHelo = false
        longMonologueResidentIdx = -1
        return
    endif

    if q2Stg >= 30 && q3Stg < 15
        isPlayingLongMonologue = false
        isPlayingShortHelo = false
        longMonologueResidentIdx = -1
        return
    endif

    bool skipCrisisTrio = (q2Stg >= 15 && q2Stg < 20)

    int talkingIdx = -1
    Actor talkingActor = None
    float talkingDist = 99999.0
    float talkingDz = 99999.0

    float pz = player.GetPositionZ()
    int rIdx = 0
    while rIdx < 8
        if !(skipCrisisTrio && rIdx == 3)
            Actor rActor = Game.GetFormFromFile(0x00002150 + rIdx, "Vault13Chronicles.esp") as Actor
            if rActor != None && !rActor.IsDisabled() && !rActor.IsDead()
                float d = player.GetDistance(rActor)
                float dz = pz - rActor.GetPositionZ()
                if dz < 0.0
                    dz = -dz
                endif
                if rActor.IsTalking() && rIdx != silencedResidentIdx
                    if talkingActor == None
                        talkingIdx = rIdx
                        talkingActor = rActor
                        talkingDist = d
                        talkingDz = dz
                    else
                        SilenceResidentActor(rActor)
                    endif
                endif
            endif
        endif
        rIdx += 1
    endwhile
    silencedResidentIdx = -1

    if talkingActor == None
        isPlayingLongMonologue = false
        isPlayingShortHelo = false
        longMonologueResidentIdx = -1
        return
    endif

    if talkingDist > 300.0 || talkingDz > 145.0
        silencedResidentIdx = talkingIdx
        isPlayingLongMonologue = false
        isPlayingShortHelo = false
        longMonologueResidentIdx = -1
        SilenceResidentActor(talkingActor)
    endif
EndFunction

Function UnstickOrphanedJacorenScenes()
    Actor jacoren = Game.GetFormFromFile(0x00002110, "Vault13Chronicles.esp") as Actor
    if jacoren != None
        jacoren.BlockActivation(false, false)
        if jacoren.IsInDialogueWithPlayer() || jacoren.IsTalking()
            return
        endif
    endif
    if Utility.IsInMenuMode()
        return
    endif
    int[] sceneIDs = new int[10]
    sceneIDs[0] = 0x00004100
    sceneIDs[1] = 0x00004101
    sceneIDs[2] = 0x00005100
    sceneIDs[3] = 0x00005101
    sceneIDs[4] = 0x00006100
    sceneIDs[5] = 0x00006101
    sceneIDs[6] = 0x00007100
    sceneIDs[7] = 0x00007101
    sceneIDs[8] = 0x00008100
    sceneIDs[9] = 0x00008101
    int sIdx = 0
    while sIdx < 10
        Scene sc = Game.GetFormFromFile(sceneIDs[sIdx], "Vault13Chronicles.esp") as Scene
        if sc != None && sc.IsPlaying()
            sc.Stop()
        endif
        sIdx += 1
    endwhile
EndFunction

bool Function IsJacorenInDialogueOrScene()
    Actor jacoren = Game.GetFormFromFile(0x00002110, "Vault13Chronicles.esp") as Actor
    if jacoren != None && (jacoren.IsInDialogueWithPlayer() || jacoren.IsTalking())
        return true
    endif
    Actor theresa = Game.GetFormFromFile(0x00002153, "Vault13Chronicles.esp") as Actor
    if theresa != None && theresa.IsInDialogueWithPlayer()
        return true
    endif
    int[] sceneIDs = new int[11]
    sceneIDs[0] = 0x00004100
    sceneIDs[1] = 0x00004101
    sceneIDs[2] = 0x00005100
    sceneIDs[3] = 0x00005101
    sceneIDs[4] = 0x00006100
    sceneIDs[5] = 0x00006101
    sceneIDs[6] = 0x00007100
    sceneIDs[7] = 0x00007101
    sceneIDs[8] = 0x00008100
    sceneIDs[9] = 0x00008101
    sceneIDs[10] = 0x00005104
    int sIdx = 0
    while sIdx < 11
        Scene sc = Game.GetFormFromFile(sceneIDs[sIdx], "Vault13Chronicles.esp") as Scene
        if sc != None && sc.IsPlaying()
            bool actDone = false
            if sIdx <= 1
                actDone = (Self.IsCompleted() || Self.GetStage() >= 40)
            elseif sIdx <= 3
                Quest q2chk = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as Quest
                actDone = (q2chk != None && (q2chk.IsCompleted() || q2chk.GetStage() >= 40))
            elseif sIdx <= 5
                Quest q3chk = Game.GetFormFromFile(0x00006002, "Vault13Chronicles.esp") as Quest
                actDone = (q3chk != None && (q3chk.IsCompleted() || q3chk.GetStage() >= 40))
            elseif sIdx <= 7
                Quest q4chk = Game.GetFormFromFile(0x00007000, "Vault13Chronicles.esp") as Quest
                actDone = (q4chk != None && (q4chk.IsCompleted() || q4chk.GetStage() >= 40))
            elseif sIdx <= 9
                Quest q5chk = Game.GetFormFromFile(0x00008000, "Vault13Chronicles.esp") as Quest
                actDone = (q5chk != None && (q5chk.IsCompleted() || q5chk.GetStage() >= 40))
            endif
            if sIdx < 10 && !Utility.IsInMenuMode() && (jacoren == None || (!jacoren.IsTalking() && !jacoren.IsInDialogueWithPlayer()))
                sc.Stop()
            elseif !actDone
                return true
            endif
        endif
        sIdx += 1
    endwhile
    return false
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

Function RegisterPlayerEvents()
    Actor player = Game.GetPlayer()
    if player != None
        RegisterForRemoteEvent(player, "OnPlayerLoadGame")
        RegisterForRemoteEvent(player, "OnItemEquipped")
        RegisterForRemoteEvent(player, "OnLocationChange")
    endif
    Terminal mnemoTermBase = Game.GetFormFromFile(0x00001130, "Vault13Chronicles.esp") as Terminal
    if mnemoTermBase != None
        RegisterForRemoteEvent(mnemoTermBase, "OnMenuItemRun")
    endif
    Terminal overseerTermBase = Game.GetFormFromFile(0x00001131, "Vault13Chronicles.esp") as Terminal
    if overseerTermBase != None
        RegisterForRemoteEvent(overseerTermBase, "OnMenuItemRun")
    endif
    Terminal v15BarracksTermBase = Game.GetFormFromFile(0x0000113C, "Vault13Chronicles.esp") as Terminal
    if v15BarracksTermBase != None
        RegisterForRemoteEvent(v15BarracksTermBase, "OnMenuItemRun")
    endif
    Terminal v15EngTermBase = Game.GetFormFromFile(0x0000113D, "Vault13Chronicles.esp") as Terminal
    if v15EngTermBase != None
        RegisterForRemoteEvent(v15EngTermBase, "OnMenuItemRun")
    endif
    ObjectReference jacRefReg = Game.GetFormFromFile(0x00002110, "Vault13Chronicles.esp") as ObjectReference
    if jacRefReg != None
        RegisterForRemoteEvent(jacRefReg, "OnActivate")
    endif
    Scene act1IntroScReg = Game.GetFormFromFile(0x00004100, "Vault13Chronicles.esp") as Scene
    if act1IntroScReg != None
        RegisterForRemoteEvent(act1IntroScReg, "OnEnd")
    endif
    Scene act1RetScReg = Game.GetFormFromFile(0x00004101, "Vault13Chronicles.esp") as Scene
    if act1RetScReg != None
        RegisterForRemoteEvent(act1RetScReg, "OnEnd")
    endif
    int rIdx = 0
    while rIdx < 8
        ObjectReference rRef = Game.GetFormFromFile(0x00002150 + rIdx, "Vault13Chronicles.esp") as ObjectReference
        if rRef != None
            RegisterForRemoteEvent(rRef, "OnActivate")
        endif
        rIdx += 1
    endwhile
    int kRegIdx = 0
    while kRegIdx < 12
        int kRegFid = 0x0000254E + kRegIdx
        if kRegFid != 0x00002551
            Actor kRegAct = Game.GetFormFromFile(kRegFid, "Vault13Chronicles.esp") as Actor
            if kRegAct != None
                RegisterForRemoteEvent(kRegAct as ObjectReference, "OnActivate")
                if !kRegAct.IsDead()
                    RegisterForHitEvent(kRegAct)
                endif
            endif
        endif
        kRegIdx += 1
    endwhile
EndFunction

Function UnlockVault15Armory()
    if v15ArmoryUnlocked || v15BarracksDoorsOpened
        return
    endif
    v15ArmoryUnlocked = true
    UnlockAndOpenVault15BarracksDoors()
EndFunction

Function UnlockVault15CommandCenter()
    if v15CmdUnlocked || v15BarracksDoorsOpened
        return
    endif
    v15CmdUnlocked = true
    UnlockAndOpenVault15BarracksDoors()
EndFunction

Function UnlockAndOpenVault15BarracksDoors()
    if v15BarracksDoorsOpened
        return
    endif
    v15BarracksDoorsOpened = true
    v15ArmoryUnlocked = true
    v15CmdUnlocked = true
    ObjectReference barracksTerm = Game.GetFormFromFile(0x00002536, "Vault13Chronicles.esp") as ObjectReference
    if barracksTerm != None && barracksTerm.IsLocked()
        barracksTerm.Lock(false, false)
    endif
    ObjectReference d80 = Game.GetFormFromFile(0x00002580, "Vault13Chronicles.esp") as ObjectReference
    if d80 != None
        if d80.IsDisabled()
            d80.Enable(false)
        endif
        d80.Lock(false, false)
        d80.SetOpen(true)
    endif
    ObjectReference d81 = Game.GetFormFromFile(0x00002581, "Vault13Chronicles.esp") as ObjectReference
    if d81 != None
        if d81.IsDisabled()
            d81.Enable(false)
        endif
        d81.Lock(false, false)
        d81.SetOpen(true)
    endif
    ObjectReference d82 = Game.GetFormFromFile(0x00002582, "Vault13Chronicles.esp") as ObjectReference
    if d82 != None
        if d82.IsDisabled()
            d82.Enable(false)
        endif
        d82.Lock(false, false)
        d82.SetOpen(true)
    endif
    Debug.Notification("[Terminal de Seguridad] ¡Contraseña aceptada! Esclusas blindadas del sector Khan desbloqueadas y abiertas.")
EndFunction

Function ForceAllAct1Aliases()
    ForceQuestAlias(0, 0x00002110)
    ForceQuestAlias(1, 0x00002510)
    ForceQuestAlias(2, 0x00003005)
    ForceQuestAlias(3, 0x00002003)
    ForceQuestAlias(4, 0x00003502)
    ForceQuestAlias(5, 0x00002101)
    ForceQuestAlias(6, 0x00003501)
    ForceQuestAlias(7, 0x00002503)
    if portalMenuClicked || Self.GetStage() >= 16
        ForceQuestAlias(8, 0x00002003)
    else
        ForceQuestAlias(8, 0x00002035)
    endif
    if Self.GetStage() >= 30 || hydroCoreAnalyzedInTerm
        ForceQuestAlias(9, 0x00002110)
    else
        ForceQuestAlias(9, 0x00002130)
    endif
    ForceQuestAlias(10, 0x00002559)
EndFunction

Function SetOverseerTelemetryState(int aiMode)
    ObjectReference wpTerm = Game.GetFormFromFile(0x00002180, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference wpMap = Game.GetFormFromFile(0x00002181, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference ltRedScan = Game.GetFormFromFile(0x00002182, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference ltGreenTerm = Game.GetFormFromFile(0x00002183, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference ltGreenMap = Game.GetFormFromFile(0x00002184, "Vault13Chronicles.esp") as ObjectReference

    if wpTerm != None && wpTerm.IsDisabled()
        wpTerm.Enable(false)
    endif
    if wpMap != None && wpMap.IsDisabled()
        wpMap.Enable(false)
    endif

    if aiMode == 1
        if ltRedScan != None && ltRedScan.IsDisabled()
            ltRedScan.Enable(false)
        endif
        if ltGreenTerm != None && !ltGreenTerm.IsDisabled()
            ltGreenTerm.Disable(false)
        endif
        if ltGreenMap != None && !ltGreenMap.IsDisabled()
            ltGreenMap.Disable(false)
        endif
    elseif aiMode == 2
        if ltRedScan != None && !ltRedScan.IsDisabled()
            ltRedScan.Disable(false)
        endif
        if ltGreenTerm != None && ltGreenTerm.IsDisabled()
            ltGreenTerm.Enable(false)
        endif
        if ltGreenMap != None && ltGreenMap.IsDisabled()
            ltGreenMap.Enable(false)
        endif
    else
        if ltRedScan != None && !ltRedScan.IsDisabled()
            ltRedScan.Disable(false)
        endif
        if ltGreenTerm != None && !ltGreenTerm.IsDisabled()
            ltGreenTerm.Disable(false)
        endif
        if ltGreenMap != None && !ltGreenMap.IsDisabled()
            ltGreenMap.Disable(false)
        endif
    endif
EndFunction

Function StartHydroCoreAnalysisSequence()
    if hydroCoreAnalyzedInTerm
        return
    endif
    SetOverseerTelemetryState(1)
    Actor player = Game.GetPlayer()
    Form hydroLog = Game.GetFormFromFile(0x00001110, "Vault13Chronicles.esp")
    if player != None && hydroLog != None && player.GetItemCount(hydroLog) == 0
        player.AddItem(hydroLog, 1, true)
    endif
    Actor jacoren = Game.GetFormFromFile(0x00002110, "Vault13Chronicles.esp") as Actor
    ObjectReference wpTerm = Game.GetFormFromFile(0x00002180, "Vault13Chronicles.esp") as ObjectReference
    if jacoren != None && player != None
        jacoren.SetLookAt(player, false)
    endif
    if !hydroCoreWalkActive
        hydroCoreWalkActive = true
        hydroCoreWalkStep = 1
        if jacoren != None && wpTerm != None && jacoren.GetDistance(wpTerm) > 120.0
            StartTimer(0.15, 2)
        else
            hydroCoreWalkStep = 2
            hydroCoreWalkActive = false
        endif
    endif
EndFunction

Function AdvanceHydroCoreWalkStep()
    Actor jacoren = Game.GetFormFromFile(0x00002110, "Vault13Chronicles.esp") as Actor
    Actor player = Game.GetPlayer()
    ObjectReference wpTerm = Game.GetFormFromFile(0x00002180, "Vault13Chronicles.esp") as ObjectReference
    if jacoren == None
        hydroCoreWalkActive = false
        return
    endif

    if hydroCoreWalkStep == 1 && !hydroCoreAnalyzedInTerm
        hydroCoreWalkStep = 2
        if wpTerm != None && jacoren.GetDistance(wpTerm) > 120.0
            jacoren.PathToReference(wpTerm, 0.8)
        endif
        if player != None
            jacoren.SetLookAt(player, false)
        endif
        hydroCoreWalkActive = false
        Debug.Notification("[Supervisor Jacoren]: 'Inserta la Holocinta Hidrológica del Refugio 15 en mi Consola de Mando para decodificar la red de Vault-Tec.'")
    elseif hydroCoreWalkStep == 3
        hydroCoreWalkStep = 4
        if player != None
            jacoren.SetLookAt(player, false)
        endif
        hydroCoreWalkActive = false
        Debug.Notification("[Supervisor Jacoren]: '¡La holocinta confirma que el Chip de Agua del Refugio 12 sigue activo bajo Bakersfield! Habla conmigo.'")
    else
        hydroCoreWalkActive = false
    endif
EndFunction

Function UpdateHydroCoreSequence()
    int curStage = Self.GetStage()
    Actor jacoren = Game.GetFormFromFile(0x00002110, "Vault13Chronicles.esp") as Actor
    if curStage >= 35 || (curStage >= 30 && hydroCoreAnalyzedInTerm)
        hydroCoreAnalyzedInTerm = true
        SetOverseerTelemetryState(2)
        ForceQuestAlias(9, 0x00002110)
        if Self.IsObjectiveDisplayed(35)
            Self.SetObjectiveCompleted(35, true)
            Self.SetObjectiveDisplayed(35, false, false)
        endif
        if curStage < 40
            Self.SetStage(40)
            ApplyV13Act1Stage(40)
            return
        endif
        Scene act1RetSc40 = Game.GetFormFromFile(0x00004101, "Vault13Chronicles.esp") as Scene
        if act1RetSc40 != None && act1RetSc40.IsPlaying() && !Utility.IsInMenuMode() && (jacoren == None || (!jacoren.IsTalking() && !jacoren.IsInDialogueWithPlayer()))
            act1RetSc40.Stop()
        endif
        Quest act2Q40 = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as Quest
        if act2Q40 != None && act2Q40.GetStage() < 15
            if !act2Q40.IsRunning()
                act2Q40.Start()
            endif
            act2Q40.SetStage(15)
            V13Act2QuestScript act2S40 = act2Q40 as V13Act2QuestScript
            if act2S40 != None
                act2S40.WakeUpAct2()
            endif
        endif
        return
    endif
EndFunction

Function AnalyzeHydroCoreInOverseerTerminal()
    if hydroCoreAnalyzedInTerm || bAnalyzingHydroCore
        if hydroCoreAnalyzedInTerm && Self.GetStage() >= 40 && !bAnalyzingHydroCore
            bAnalyzingHydroCore = true
            Quest act2QReady = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as Quest
            if act2QReady != None && act2QReady.GetStage() < 15
                if !act2QReady.IsRunning()
                    act2QReady.Start()
                endif
                act2QReady.SetStage(15)
                V13Act2QuestScript act2SReady = act2QReady as V13Act2QuestScript
                if act2SReady != None
                    act2SReady.WakeUpAct2()
                endif
            endif
            Debug.Notification("[Consola del Supervisor] Holocinta del Refugio 15 ya decodificada: Coordenadas del Refugio 12 (Necrópolis) listas.")
            bAnalyzingHydroCore = false
        endif
        return
    endif
    bAnalyzingHydroCore = true
    hydroCoreAnalyzedInTerm = true

    Actor player = Game.GetPlayer()
    Form hydroLog = Game.GetFormFromFile(0x00001110, "Vault13Chronicles.esp")
    int curStage = Self.GetStage()
    if curStage < 30 && (player == None || hydroLog == None || player.GetItemCount(hydroLog) == 0)
        hydroCoreAnalyzedInTerm = false
        bAnalyzingHydroCore = false
        Debug.Notification("[Consola del Supervisor] Necesitas recuperar primero la Holocinta Hidrológica del Refugio 15.")
        return
    endif

    ObjectReference garlChest = Game.GetFormFromFile(0x00002510, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference relicDisplay1 = Game.GetFormFromFile(0x00002031, "Vault13Chronicles.esp") as ObjectReference
    Actor jacoren = Game.GetFormFromFile(0x00002110, "Vault13Chronicles.esp") as Actor
    Scene act1RetSc = Game.GetFormFromFile(0x00004101, "Vault13Chronicles.esp") as Scene
    if act1RetSc != None && act1RetSc.IsPlaying()
        act1RetSc.Stop()
    endif

    if player != None && hydroLog != None
        if player.GetItemCount(hydroLog) > 0
            player.RemoveItem(hydroLog, player.GetItemCount(hydroLog), true, None)
        endif
        if garlChest != None && garlChest.GetItemCount(hydroLog) > 0
            garlChest.RemoveItem(hydroLog, garlChest.GetItemCount(hydroLog), true, None)
        endif
    endif
    if relicDisplay1 != None && relicDisplay1.IsDisabled()
        relicDisplay1.Enable(false)
    endif

    SetOverseerTelemetryState(2)
    GiveAct1CompletionRewards()

    EffectShader constFX = Game.GetFormFromFile(0x002494E4, "Fallout4.esm") as EffectShader
    if player != None && constFX != None
        constFX.Play(player, 1.8)
    endif
    if jacoren != None && player != None
        jacoren.SetLookAt(player, false)
    endif

    Debug.Notification("[Computadora Central del Refugio 13] ¡Holocinta Hidrológica del Refugio 15 leída! Triangulando la red regional de Vault-Tec...")
    Debug.Notification("[Telemetría Vault-Tec] ¡SEÑAL PORTADORA ACTIVA DETECTADA! Refugio 12 localizado bajo Bakersfield («Necrópolis»).")

    hydroCoreWalkActive = false
    hydroCoreWalkStep = 4

    if Self.GetStage() < 40
        Self.SetStage(40)
    endif
    ApplyV13Act1Stage(40)
    Quest act2QNow = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as Quest
    if act2QNow != None
        if !act2QNow.IsRunning()
            act2QNow.Start()
        endif
        if act2QNow.GetStage() < 15
            act2QNow.SetStage(15)
        endif
        V13Act2QuestScript act2SNow = act2QNow as V13Act2QuestScript
        if act2SNow != None
            act2SNow.WakeUpAct2()
        endif
    endif
    bAnalyzingHydroCore = false
EndFunction

Function ActivateTemporalPortal()
    if portalActivated
        return
    endif
    portalMenuClicked = true
    portalActivated = true
    bunkerVisited = true
    ObjectReference mnemoV13Door = Game.GetFormFromFile(0x00002003, "Vault13Chronicles.esp") as ObjectReference
    if mnemoV13Door != None
        mnemoV13Door.Enable(false)
        mnemoV13Door.Lock(false, false)
    endif
    ForceQuestAlias(8, 0x00002003)
    ForceQuestAlias(3, 0x00002003)
    Self.SetObjectiveCompleted(15, true)
    Self.SetObjectiveDisplayed(15, false, false)
    if !Self.IsObjectiveDisplayed(16)
        Self.SetObjectiveDisplayed(16, true, false)
        Self.SetActive(true)
    endif
    Debug.Notification("[Archivo Mnemosyne] ¡Puerta Dimensional/Temporal activada! Cruza la esclusa hacia el Refugio 13 (5 Dic 2161).")
    if Self.GetStage() < 16
        Self.SetStage(16)
    endif
    ApplyV13Act1Stage(16)
EndFunction

int Function GetEnabledVault13ExitDoorFid(int aiPreferredFid)
    if aiPreferredFid != 0
        ObjectReference prefDoor = Game.GetFormFromFile(aiPreferredFid, "Vault13Chronicles.esp") as ObjectReference
        if prefDoor != None && !prefDoor.IsDisabled()
            return aiPreferredFid
        endif
    endif
    int[] doorFids = new int[5]
    doorFids[0] = 0x00002143
    doorFids[1] = 0x00002144
    doorFids[2] = 0x00002145
    doorFids[3] = 0x00002142
    doorFids[4] = 0x00002101
    int idx = 0
    while idx < 5
        ObjectReference candDoor = Game.GetFormFromFile(doorFids[idx], "Vault13Chronicles.esp") as ObjectReference
        if candDoor != None && !candDoor.IsDisabled()
            return doorFids[idx]
        endif
        idx += 1
    endwhile
    ObjectReference baseDoor = Game.GetFormFromFile(0x00002101, "Vault13Chronicles.esp") as ObjectReference
    if baseDoor != None && baseDoor.IsDisabled()
        baseDoor.Enable(false)
    endif
    return 0x00002101
EndFunction

Function SyncVault13ExpeditionDoors()
    Quest q1 = Game.GetFormFromFile(0x00004000, "Vault13Chronicles.esp") as Quest
    Quest q2 = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as Quest
    Quest q3 = Game.GetFormFromFile(0x00006002, "Vault13Chronicles.esp") as Quest
    Quest q4 = Game.GetFormFromFile(0x00007000, "Vault13Chronicles.esp") as Quest
    Quest q5 = Game.GetFormFromFile(0x00008000, "Vault13Chronicles.esp") as Quest

    int activeAct = 1
    int activeStage = 0
    if q1 != None
        activeStage = q1.GetStage()
    endif
    if q2 != None && q2.GetStage() >= 15
        activeAct = 2
        activeStage = q2.GetStage()
    endif
    if q3 != None && q3.GetStage() >= 15
        activeAct = 3
        activeStage = q3.GetStage()
    endif
    if q4 != None && q4.GetStage() >= 15 && !q4.IsCompleted()
        activeAct = 4
        activeStage = q4.GetStage()
    elseif q5 != None && q5.GetStage() >= 15
        activeAct = 5
        activeStage = q5.GetStage()
    elseif q4 != None && q4.GetStage() >= 15
        activeAct = 4
        activeStage = q4.GetStage()
    endif

    V13Act4QuestScript act4DoorS = q4 as V13Act4QuestScript
    bool inMariposaDoorNow = (act4DoorS != None && act4DoorS.IsPlayerInMariposa(Game.GetPlayer()))
    bool act4DoorDestroyed = (q4 != None && !inMariposaDoorNow && ((act4DoorS != None && act4DoorS.IsMariposaCollapsed()) || ((q4.GetStage() >= 30 || q4.IsCompleted()) && (act4DoorS == None || !act4DoorS.IsMariposaCountdownActive()))))

    int[] expDoors = new int[5]
    expDoors[0] = 0x00002101
    expDoors[1] = 0x00002142
    expDoors[2] = 0x00002143
    expDoors[3] = 0x00002144
    expDoors[4] = 0x00002145

    int dIdx = 0
    while dIdx < 5
        ObjectReference dRef = Game.GetFormFromFile(expDoors[dIdx], "Vault13Chronicles.esp") as ObjectReference
        if dRef != None
            if (dIdx + 1) == activeAct
                if dRef.IsDisabled()
                    dRef.EnableNoWait()
                endif
                if dRef.Is3DLoaded() || IsPlayerInAny2161Cell()
                    if (activeAct == 2 && activeStage < 20) || (activeAct == 4 && act4DoorDestroyed)
                        if !dRef.IsLocked()
                            dRef.SetLockLevel(253)
                            dRef.Lock(true, false)
                        endif
                    else
                        if dRef.IsLocked()
                            dRef.Lock(false, false)
                        endif
                    endif
                endif
                if dRef.Is3DLoaded()
                    if Math.Abs(dRef.GetPositionX() - (-176.0)) > 2.0 || Math.Abs(dRef.GetPositionY() - (-4368.0)) > 2.0 || Math.Abs(dRef.GetPositionZ() - (-272.0)) > 2.0
                        dRef.SetPosition(-176.0, -4368.0, -272.0)
                        dRef.SetAngle(0.0, 0.0, 270.0)
                    endif
                endif
            else
                if !dRef.IsDisabled()
                    dRef.DisableNoWait()
                endif
            endif
        endif
        dIdx += 1
    endwhile

    ObjectReference extDoorSync = Game.GetFormFromFile(0x00003005, "Vault13Chronicles.esp") as ObjectReference
    if extDoorSync != None
        if extDoorSync.IsDisabled()
            extDoorSync.EnableNoWait()
        endif
        if extDoorSync.Is3DLoaded()
            if extDoorSync.IsLocked()
                extDoorSync.Lock(false, false)
            endif
            extDoorSync.SetPosition(-96792.0, 94044.0, 7650.0)
            extDoorSync.SetAngle(0.0, 0.0, 90.0)
        endif
    endif

    if Self.GetStage() >= 20
        portalMenuClicked = true
        portalActivated = true
    elseif Self.GetStage() == 16 && portalMenuClicked
        portalActivated = true
    endif

    ObjectReference mnemoV13Door = Game.GetFormFromFile(0x00002003, "Vault13Chronicles.esp") as ObjectReference
    if mnemoV13Door != None
        if mnemoV13Door.IsDisabled()
            mnemoV13Door.EnableNoWait()
        endif
        if mnemoV13Door.Is3DLoaded()
            mnemoV13Door.SetPosition(-107.43, -752.59, 0.0)
            mnemoV13Door.SetAngle(0.0, 0.0, 351.4065)
            if portalActivated
                if mnemoV13Door.IsLocked()
                    mnemoV13Door.Lock(false, false)
                endif
            else
                if !mnemoV13Door.IsLocked()
                    mnemoV13Door.SetLockLevel(255)
                    mnemoV13Door.Lock(true, false)
                endif
            endif
        endif
    endif
    ObjectReference mnemoDoorFrame = Game.GetFormFromFile(0x00002004, "Vault13Chronicles.esp") as ObjectReference
    if mnemoDoorFrame != None && mnemoDoorFrame.IsDisabled()
        mnemoDoorFrame.EnableNoWait()
    endif
    ObjectReference mnemoDoorShaft = Game.GetFormFromFile(0x00002005, "Vault13Chronicles.esp") as ObjectReference
    if mnemoDoorShaft != None && mnemoDoorShaft.IsDisabled()
        mnemoDoorShaft.EnableNoWait()
    endif
    ObjectReference mnemoLounger = Game.GetFormFromFile(0x00002036, "Vault13Chronicles.esp") as ObjectReference
    if mnemoLounger != None
        if mnemoLounger.IsDisabled()
            mnemoLounger.EnableNoWait()
        endif
    endif
    ObjectReference mnemoRadarScr = Game.GetFormFromFile(0x000901EE, "Vault13Chronicles.esp") as ObjectReference
    if mnemoRadarScr != None && !mnemoRadarScr.IsDisabled()
        mnemoRadarScr.DisableNoWait(false)
    endif
    ObjectReference legacyMnemoDesk = Game.GetFormFromFile(0x00090097, "Vault13Chronicles.esp") as ObjectReference
    if legacyMnemoDesk != None && !legacyMnemoDesk.IsDisabled()
        legacyMnemoDesk.DisableNoWait(false)
    endif
    ObjectReference mnemoDeskSync = Game.GetFormFromFile(0x00002037, "Vault13Chronicles.esp") as ObjectReference
    if mnemoDeskSync != None
        if mnemoDeskSync.IsDisabled()
            mnemoDeskSync.EnableNoWait()
        endif
        if mnemoDeskSync.Is3DLoaded()
            mnemoDeskSync.SetMotionType(mnemoDeskSync.Motion_Keyframed, false)
            mnemoDeskSync.SetPosition(-305.2216, -1013.4984, 0.0)
            mnemoDeskSync.SetAngle(0.0, 0.0, 171.41)
        endif
    endif
    ObjectReference mnemoTermSync = Game.GetFormFromFile(0x00002035, "Vault13Chronicles.esp") as ObjectReference
    if mnemoTermSync != None && !mnemoTermSync.IsDisabled() && mnemoTermSync.Is3DLoaded()
        V13TermMnemosyneScript mnemoTS = mnemoTermSync as V13TermMnemosyneScript
        if mnemoTS != None
            mnemoTS.HealDisplacedMnemosyneClutter()
        endif
    endif

    ObjectReference v13MnemoDoor = Game.GetFormFromFile(0x00002104, "Vault13Chronicles.esp") as ObjectReference
    if v13MnemoDoor != None
        if v13MnemoDoor.IsDisabled()
            v13MnemoDoor.EnableNoWait()
        endif
        if v13MnemoDoor.Is3DLoaded()
            if v13MnemoDoor.IsLocked()
                v13MnemoDoor.Lock(false, false)
            endif
            v13MnemoDoor.SetPosition(-2885.0, -4020.0, -16.0)
            v13MnemoDoor.SetAngle(0.0, 0.0, 180.0)
        endif
    endif
    ObjectReference v13MnemoMat = Game.GetFormFromFile(0x00002187, "Vault13Chronicles.esp") as ObjectReference
    if v13MnemoMat != None && v13MnemoMat.IsDisabled()
        v13MnemoMat.EnableNoWait()
    endif

    ObjectReference oldSyncRoom = Game.GetFormFromFile(0x00003406, "Vault13Chronicles.esp") as ObjectReference
    if oldSyncRoom != None && !oldSyncRoom.IsDisabled()
        if oldSyncRoom.Is3DLoaded()
            oldSyncRoom.SetPosition(0.0, 0.0, -3000.0)
        endif
        oldSyncRoom.DisableNoWait()
    endif

    if !californiaCoordsSyncedOnce && IsPlayerInAny2161Cell()
        SyncAllCaliforniaPersistentCoords()
    endif

    Quest q3Gate = Game.GetFormFromFile(0x00006002, "Vault13Chronicles.esp") as Quest
    Quest q4Gate = Game.GetFormFromFile(0x00007000, "Vault13Chronicles.esp") as Quest
    Quest q5Gate = Game.GetFormFromFile(0x00008000, "Vault13Chronicles.esp") as Quest
    Quest qGlowGate = Game.GetFormFromFile(0x00013000, "Vault13Chronicles.esp") as Quest
    V13Act3QuestScript act3GateS = q3Gate as V13Act3QuestScript
    V13Act4QuestScript act4GateS = q4Gate as V13Act4QuestScript
    V13Act5QuestScript act5GateS = q5Gate as V13Act5QuestScript
    bool inMariposaNow = (act4GateS != None && act4GateS.IsPlayerInMariposa(Game.GetPlayer()))
    bool inCathNow = (act5GateS != None && act5GateS.IsPlayerInCathedral(Game.GetPlayer()))
    bool lostHillsAdmitted = (qGlowGate != None && qGlowGate.GetStage() >= 30) || (act3GateS != None && act3GateS.IsLostHillsAdmitted())
    bool act4Destroyed = (q4Gate != None && !inMariposaNow && ((act4GateS != None && act4GateS.IsMariposaCollapsed()) || ((q4Gate.GetStage() >= 30 || q4Gate.IsCompleted()) && (act4GateS == None || !act4GateS.IsMariposaCountdownActive()))))
    bool act4Unlocked = (q4Gate != None && q4Gate.GetStage() >= 15) && !act4Destroyed
    bool act5Destroyed = (q5Gate != None && q5Gate.GetStage() >= 30 && !inCathNow && (act5GateS == None || !act5GateS.IsNuclearCountdownActive()))
    bool act5Unlocked = (q5Gate != None && q5Gate.GetStage() >= 15) || inCathNow || (q3Gate != None && (q3Gate.IsCompleted() || q3Gate.GetStage() >= 40))

    ObjectReference westTekHatch = Game.GetFormFromFile(0x00003601, "Vault13Chronicles.esp") as ObjectReference
    if westTekHatch != None
        if westTekHatch.IsDisabled()
            westTekHatch.EnableNoWait()
        endif
        if (westTekHatch.Is3DLoaded() || IsPlayerInAny2161Cell()) && westTekHatch.IsLocked()
            westTekHatch.Lock(false, false)
        endif
    endif

    int sdIdx = 0
    while sdIdx < 10
        ObjectReference sdRef = Game.GetFormFromFile(0x00003500 + sdIdx, "Vault13Chronicles.esp") as ObjectReference
        if sdRef != None
            if (sdIdx == 8 && act4Destroyed) || (sdIdx == 9 && act5Destroyed)
                if sdRef.Is3DLoaded() || IsPlayerInAny2161Cell()
                    sdRef.SetLockLevel(253)
                    sdRef.Lock(true, false)
                endif
                if !sdRef.IsDisabled() && !(sdIdx == 8 && act4GateS != None && act4GateS.IsMariposaWaitingFlash())
                    sdRef.DisableNoWait()
                endif
            else
                if sdRef.IsDisabled()
                    sdRef.EnableNoWait()
                endif
                if sdIdx == 9 && act5Unlocked
                    sdRef.SetLockLevel(0)
                    sdRef.Lock(false, false)
                elseif sdRef.Is3DLoaded() || IsPlayerInAny2161Cell()
                    if sdIdx == 7
                        if lostHillsAdmitted
                            if sdRef.IsLocked()
                                sdRef.Lock(false, false)
                            endif
                        else
                            if !lostHillsMasterLockInitialized || !sdRef.IsLocked()
                                sdRef.SetLockLevel(253)
                                sdRef.Lock(true, false)
                                lostHillsMasterLockInitialized = true
                            endif
                        endif
                    elseif sdIdx == 8 && !act4Unlocked
                        sdRef.SetLockLevel(253)
                        sdRef.Lock(true, false)
                    elseif sdIdx == 9 && !act5Unlocked
                        sdRef.SetLockLevel(253)
                        sdRef.Lock(true, false)
                    else
                        if sdRef.IsLocked()
                            sdRef.Lock(false, false)
                        endif
                    endif
                endif
            endif
        endif
        sdIdx += 1
    endwhile
    ObjectReference oldDupDoor = Game.GetFormFromFile(0x0000350A, "Vault13Chronicles.esp") as ObjectReference
    if oldDupDoor != None && !oldDupDoor.IsDisabled()
        if oldDupDoor.Is3DLoaded()
            oldDupDoor.SetPosition(-6400.0, 32940.0, -3000.0)
        endif
        oldDupDoor.DisableNoWait()
    endif

    ; Always keep old greybox hostile raid actors in Lost Hills disabled
    ObjectReference kragRef = Game.GetFormFromFile(0x00002B11, "Vault13Chronicles.esp") as ObjectReference
    if kragRef != None && !kragRef.IsDisabled()
        kragRef.DisableNoWait()
    endif
    ObjectReference kragG1 = Game.GetFormFromFile(0x00002B12, "Vault13Chronicles.esp") as ObjectReference
    if kragG1 != None && !kragG1.IsDisabled()
        kragG1.DisableNoWait()
    endif
    int act3GIdx = 0
    while act3GIdx < 7
        ObjectReference bGuard = Game.GetFormFromFile(0x00002B20 + act3GIdx, "Vault13Chronicles.esp") as ObjectReference
        if bGuard != None && !bGuard.IsDisabled()
            bGuard.DisableNoWait()
        endif
        act3GIdx += 1
    endwhile

    if !act4Unlocked
        ObjectReference ltRef = Game.GetFormFromFile(0x00002C11, "Vault13Chronicles.esp") as ObjectReference
        if ltRef != None && !ltRef.IsDisabled()
            ltRef.DisableNoWait()
        endif
        ObjectReference ltG1 = Game.GetFormFromFile(0x00002C12, "Vault13Chronicles.esp") as ObjectReference
        if ltG1 != None && !ltG1.IsDisabled()
            ltG1.DisableNoWait()
        endif
        int act4GIdx = 0
        while act4GIdx < 7
            ObjectReference cGuard = Game.GetFormFromFile(0x00002C20 + act4GIdx, "Vault13Chronicles.esp") as ObjectReference
            if cGuard != None && !cGuard.IsDisabled()
                cGuard.DisableNoWait()
            endif
            act4GIdx += 1
        endwhile
        ObjectReference extMariposaSentry = Game.GetFormFromFile(0x0000358D, "Vault13Chronicles.esp") as ObjectReference
        if extMariposaSentry != None && !extMariposaSentry.IsDisabled()
            extMariposaSentry.DisableNoWait()
        endif
    endif

    if !act5Unlocked
        ObjectReference masterRef = Game.GetFormFromFile(0x00002D11, "Vault13Chronicles.esp") as ObjectReference
        if masterRef != None && !masterRef.IsDisabled()
            masterRef.DisableNoWait()
        endif
        ObjectReference morphRef = Game.GetFormFromFile(0x00002D12, "Vault13Chronicles.esp") as ObjectReference
        if morphRef != None && !morphRef.IsDisabled()
            morphRef.DisableNoWait()
        endif
        int act5GIdx = 0
        while act5GIdx < 7
            ObjectReference dGuard = Game.GetFormFromFile(0x00002D20 + act5GIdx, "Vault13Chronicles.esp") as ObjectReference
            if dGuard != None && !dGuard.IsDisabled()
                dGuard.DisableNoWait()
            endif
            act5GIdx += 1
        endwhile
    endif

    if IsPlayerInAny2161Cell()
        int ftIdx = 0
        while ftIdx < 31
            ObjectReference ftRef = Game.GetFormFromFile(0x00003510 + ftIdx, "Vault13Chronicles.esp") as ObjectReference
            if ftRef != None && ftRef.IsDisabled()
                ftRef.EnableNoWait()
            endif
            ftIdx += 1
        endwhile

        int ecIdx = 0
        while ecIdx < 28
            if ecIdx != 13 || act4Unlocked
                Actor ecAct = Game.GetFormFromFile(0x00003580 + ecIdx, "Vault13Chronicles.esp") as Actor
                if ecAct != None && ecAct.IsDisabled()
                    ecAct.EnableNoWait()
                endif
            endif
            ecIdx += 1
        endwhile
    endif

    Cell c2200 = Game.GetFormFromFile(0x00002200, "Vault13Chronicles.esp") as Cell
    ObjectReference caveExitDoor = Game.GetFormFromFile(0x00002206, "Vault13Chronicles.esp") as ObjectReference
    if caveExitDoor != None
        if caveExitDoor.IsDisabled()
            caveExitDoor.EnableNoWait()
        endif
        if caveExitDoor.Is3DLoaded() || (Game.GetPlayer() != None && c2200 != None && Game.GetPlayer().GetParentCell() == c2200)
            float dxCaveExit = caveExitDoor.GetPositionX() - 6736.0
            float dyCaveExit = caveExitDoor.GetPositionY() + 4255.0
            float dzCaveExit = caveExitDoor.GetPositionZ() - 388.0
            float daCaveExit = caveExitDoor.GetAngleZ() - 71.811373
            if dxCaveExit < -2.0 || dxCaveExit > 2.0 || dyCaveExit < -2.0 || dyCaveExit > 2.0 || dzCaveExit < -2.0 || dzCaveExit > 2.0 || daCaveExit < -1.0 || daCaveExit > 1.0
                caveExitDoor.SetPosition(6736.0, -4255.0, 388.0)
                caveExitDoor.SetAngle(0.0, 0.0, 71.811373)
            endif
            if caveExitDoor.IsLocked()
                caveExitDoor.Lock(false, false)
            endif
        endif
    endif
    int cdIdx = 0
    while cdIdx < 5
        ObjectReference oldCaveDoor = Game.GetFormFromFile(0x00002211 + cdIdx, "Vault13Chronicles.esp") as ObjectReference
        if oldCaveDoor != None && !oldCaveDoor.IsDisabled()
            oldCaveDoor.DisableNoWait()
        endif
        cdIdx += 1
    endwhile
EndFunction

Function PurgeIntrudersFromVault13()
    Actor player = Game.GetPlayer()
    if player == None || !player.IsInCombat() || IsJacorenInDialogueOrScene()
        return
    endif
    Cell v13Cell = Game.GetFormFromFile(0x00002100, "Vault13Chronicles.esp") as Cell
    Cell mnemoCell = Game.GetFormFromFile(0x00002000, "Vault13Chronicles.esp") as Cell
    Cell caveCell = Game.GetFormFromFile(0x00002200, "Vault13Chronicles.esp") as Cell
    if v13Cell == None
        return
    endif

    bool playerInSanctuary = false
    Cell pCell = player.GetParentCell()
    if pCell == v13Cell || (mnemoCell != None && pCell == mnemoCell) || (caveCell != None && pCell == caveCell)
        playerInSanctuary = true
    endif
    if !playerInSanctuary
        return
    endif

    int kIdx = 0
    while kIdx < 12
        Actor kActor = Game.GetFormFromFile(0x0000254E + kIdx, "Vault13Chronicles.esp") as Actor
        if kActor != None
            Cell kCell = kActor.GetParentCell()
            if kCell == v13Cell || (mnemoCell != None && kCell == mnemoCell) || (caveCell != None && kCell == caveCell)
                kActor.StopCombat()
                kActor.Disable(false)
            elseif playerInSanctuary && kActor.IsInCombat()
                kActor.StopCombat()
            endif
        endif
        kIdx += 1
    endwhile

    int vcIdx = 0
    while vcIdx < 20
        Actor vcActor = Game.GetFormFromFile(0x000025D0 + vcIdx, "Vault13Chronicles.esp") as Actor
        if vcActor != None
            Cell vcCell = vcActor.GetParentCell()
            if vcCell == v13Cell || (mnemoCell != None && vcCell == mnemoCell) || (caveCell != None && vcCell == caveCell)
                vcActor.StopCombat()
                vcActor.Disable(false)
            elseif playerInSanctuary && vcActor.IsInCombat()
                vcActor.StopCombat()
            endif
        endif
        vcIdx += 1
    endwhile

    int ncIdx = 0
    while ncIdx < 14
        Actor ncActor = Game.GetFormFromFile(0x00002A60 + ncIdx, "Vault13Chronicles.esp") as Actor
        if ncActor != None
            Cell ncCell = ncActor.GetParentCell()
            if ncCell == v13Cell || (mnemoCell != None && ncCell == mnemoCell) || (caveCell != None && ncCell == caveCell)
                ncActor.StopCombat()
                ncActor.Disable(false)
            elseif playerInSanctuary && ncActor.IsInCombat()
                ncActor.StopCombat()
            endif
        endif
        ncIdx += 1
    endwhile

    int[] bossAndGuards = new int[19]
    bossAndGuards[0] = 0x00002A11
    bossAndGuards[1] = 0x00002A12
    bossAndGuards[2] = 0x00002A20
    bossAndGuards[3] = 0x00002B11
    bossAndGuards[4] = 0x00002B12
    bossAndGuards[5] = 0x00002B20
    bossAndGuards[6] = 0x00002B21
    bossAndGuards[7] = 0x00002B22
    bossAndGuards[8] = 0x00002B23
    bossAndGuards[9] = 0x00002B24
    bossAndGuards[10] = 0x00002C11
    bossAndGuards[11] = 0x00002C12
    bossAndGuards[12] = 0x00002C20
    bossAndGuards[13] = 0x00002C21
    bossAndGuards[14] = 0x00002C22
    bossAndGuards[15] = 0x00002D11
    bossAndGuards[16] = 0x00002D12
    bossAndGuards[17] = 0x00002D20
    bossAndGuards[18] = 0x00002D21
    int bgIdx = 0
    while bgIdx < 19
        Actor bgActor = Game.GetFormFromFile(bossAndGuards[bgIdx], "Vault13Chronicles.esp") as Actor
        if bgActor != None
            Cell bgCell = bgActor.GetParentCell()
            if bgCell == v13Cell || (mnemoCell != None && bgCell == mnemoCell) || (caveCell != None && bgCell == caveCell)
                bgActor.StopCombat()
                bgActor.Disable(false)
            elseif playerInSanctuary && bgActor.IsInCombat()
                bgActor.StopCombat()
            endif
        endif
        bgIdx += 1
    endwhile

    if playerInSanctuary && player != None
        player.StopCombatAlarm()
    endif
EndFunction

Function RelocateMnemosyneExteriorForAR2Patch()
    ObjectReference extDoor = Game.GetFormFromFile(0x00003005, "Vault13Chronicles.esp") as ObjectReference
    if extDoor != None && (Math.Abs(extDoor.GetPositionX() - (-96792.0)) > 15.0 || Math.Abs(extDoor.GetPositionY() - 94044.0) > 15.0)
        if extDoor.Is3DLoaded()
            extDoor.DisableNoWait()
        endif
        extDoor.SetPosition(-96792.0, 94044.0, 7650.0)
        extDoor.SetAngle(0.0, 0.0, 90.0)
        if extDoor.IsDisabled()
            extDoor.EnableNoWait()
        endif
    endif
    ObjectReference extFT = Game.GetFormFromFile(0x00003007, "Vault13Chronicles.esp") as ObjectReference
    if extFT != None && (Math.Abs(extFT.GetPositionX() - (-95050.0)) > 15.0 || Math.Abs(extFT.GetPositionY() - 94300.0) > 15.0)
        extFT.SetPosition(-95050.0, 94300.0, 7610.0)
        extFT.SetAngle(0.0, 0.0, 90.0)
    endif
    ObjectReference newMapMarker = Game.GetFormFromFile(0x00003009, "Vault13Chronicles.esp") as ObjectReference
    if newMapMarker != None && (Math.Abs(newMapMarker.GetPositionX() - (-95400.0)) > 15.0 || Math.Abs(newMapMarker.GetPositionY() - 94300.0) > 15.0)
        newMapMarker.SetPosition(-95400.0, 94300.0, 7673.0)
        newMapMarker.SetAngle(0.0, 0.0, 0.0)
    endif
    ObjectReference portalMarker = Game.GetFormFromFile(0x0000300A, "Vault13Chronicles.esp") as ObjectReference
    if portalMarker != None && portalMarker.GetPositionY() < 88000.0
        portalMarker.SetPosition(-95850.0, 93850.0, 7650.0)
        portalMarker.SetAngle(0.0, 0.0, 0.0)
    endif
    int rIdx = 0
    while rIdx <= 92
        int rFid = 0x00003200 + rIdx
        ObjectReference pRef = Game.GetFormFromFile(rFid, "Vault13Chronicles.esp") as ObjectReference
        if pRef != None && pRef.GetPositionY() < 88000.0
            if pRef.Is3DLoaded()
                pRef.DisableNoWait()
            endif
            pRef.SetPosition(pRef.GetPositionX() - 8050.0, pRef.GetPositionY() + 13550.0, pRef.GetPositionZ() + 370.0)
            if rFid != 0x0000321D && rFid != 0x0000321E && pRef.IsDisabled()
                pRef.EnableNoWait()
            endif
        endif
        rIdx += 1
    endwhile
EndFunction

Function EnableMnemosyneAndVault13()
    RelocateMnemosyneExteriorForAR2Patch()
    Actor player = Game.GetPlayer()
    Cell mnemoCell = Game.GetFormFromFile(0x00002000, "Vault13Chronicles.esp") as Cell
    Cell v13Cell = Game.GetFormFromFile(0x00002100, "Vault13Chronicles.esp") as Cell
    if player != None
        Cell pCell = player.GetParentCell()
        if (mnemoCell != None && pCell == mnemoCell) || (v13Cell != None && pCell == v13Cell)
            bunkerVisited = true
        endif
    endif
    if Self.GetStage() >= 20
        bunkerVisited = true
        portalMenuClicked = true
        portalActivated = true
    elseif Self.GetStage() == 16 && portalMenuClicked
        bunkerVisited = true
        portalActivated = true
    endif

    ObjectReference extHatch = Game.GetFormFromFile(0x00003001, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference extDoor = Game.GetFormFromFile(0x00003005, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference extPad = Game.GetFormFromFile(0x00003006, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference extFT = Game.GetFormFromFile(0x00003007, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference oldMapMarker = Game.GetFormFromFile(0x00003002, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference oldMapMarker2 = Game.GetFormFromFile(0x00003008, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference newMapMarker = Game.GetFormFromFile(0x00003009, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference extRadar = Game.GetFormFromFile(0x00003003, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference extLight = Game.GetFormFromFile(0x00003004, "Vault13Chronicles.esp") as ObjectReference
    Actor jacoren = Game.GetFormFromFile(0x00002110, "Vault13Chronicles.esp") as Actor
    ObjectReference mnemoTerm = Game.GetFormFromFile(0x00002035, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference v13Term = Game.GetFormFromFile(0x00002130, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mapTerm1 = Game.GetFormFromFile(0x00002230, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mapTerm2 = Game.GetFormFromFile(0x00002231, "Vault13Chronicles.esp") as ObjectReference

    int sIdx = 0
    while sIdx < 8
        ObjectReference stRef = Game.GetFormFromFile(0x00003021 + sIdx, "Vault13Chronicles.esp") as ObjectReference
        if stRef != None && !stRef.IsDisabled()
            stRef.DisableNoWait()
            if stRef.Is3DLoaded()
                stRef.SetPosition(-88050.0, 81300.0, 4000.0)
            endif
        endif
        sIdx += 1
    endwhile

    int oIdx = 0
    while oIdx < 12
        ObjectReference ouRef = Game.GetFormFromFile(0x00003050 + oIdx, "Vault13Chronicles.esp") as ObjectReference
        if ouRef != None && !ouRef.IsDisabled()
            ouRef.DisableNoWait()
            if ouRef.Is3DLoaded()
                ouRef.SetPosition(-88050.0, 81300.0, 4000.0)
            endif
        endif
        oIdx += 1
    endwhile

    int oldVIdx = 0
    while oldVIdx <= 30
        ObjectReference oldVRef = Game.GetFormFromFile(0x00003100 + oldVIdx, "Vault13Chronicles.esp") as ObjectReference
        if oldVRef != None && !oldVRef.IsDisabled()
            oldVRef.DisableNoWait()
            if oldVRef.Is3DLoaded()
                oldVRef.SetPosition(-88050.0, 81300.0, 4000.0)
            endif
        endif
        oldVIdx += 1
    endwhile

    if extHatch != None && !extHatch.IsDisabled()
        extHatch.DisableNoWait()
        if extHatch.Is3DLoaded()
            extHatch.SetPosition(-88050.0, 81300.0, 4000.0)
        endif
    endif
    if extPad != None && !extPad.IsDisabled()
        extPad.DisableNoWait()
        if extPad.Is3DLoaded()
            extPad.SetPosition(-88050.0, 81300.0, 4000.0)
        endif
    endif
    if extRadar != None && !extRadar.IsDisabled()
        extRadar.DisableNoWait()
        if extRadar.Is3DLoaded()
            extRadar.SetPosition(-88050.0, 81300.0, 4000.0)
        endif
    endif
    if extLight != None && !extLight.IsDisabled()
        extLight.DisableNoWait()
        if extLight.Is3DLoaded()
            extLight.SetPosition(-88050.0, 81300.0, 4000.0)
        endif
    endif
    if oldMapMarker != None && !oldMapMarker.IsDisabled()
        oldMapMarker.DisableNoWait()
        if oldMapMarker.Is3DLoaded()
            oldMapMarker.SetPosition(-88050.0, 81300.0, 4000.0)
        endif
    endif
    if oldMapMarker2 != None && !oldMapMarker2.IsDisabled()
        oldMapMarker2.DisableNoWait()
        if oldMapMarker2.Is3DLoaded()
            oldMapMarker2.SetPosition(-88050.0, 81300.0, 4000.0)
        endif
    endif

    int vIdx = 0
    while vIdx <= 28
        ObjectReference vRef = Game.GetFormFromFile(0x00003200 + vIdx, "Vault13Chronicles.esp") as ObjectReference
        if vRef != None && vRef.IsDisabled()
            vRef.EnableNoWait()
        endif
        vIdx += 1
    endwhile
    ObjectReference badSpot1 = Game.GetFormFromFile(0x0000321D, "Vault13Chronicles.esp") as ObjectReference
    if badSpot1 != None && !badSpot1.IsDisabled()
        badSpot1.DisableNoWait()
    endif
    ObjectReference badSpot2 = Game.GetFormFromFile(0x0000321E, "Vault13Chronicles.esp") as ObjectReference
    if badSpot2 != None && !badSpot2.IsDisabled()
        badSpot2.DisableNoWait()
    endif
    int[] badV13Triggers = new int[4]
    badV13Triggers[0] = 0x0002009A
    badV13Triggers[1] = 0x00020932
    badV13Triggers[2] = 0x00020933
    badV13Triggers[3] = 0x00020BE7
    int btIdx = 0
    while btIdx < 4
        ObjectReference btRef = Game.GetFormFromFile(badV13Triggers[btIdx], "Vault13Chronicles.esp") as ObjectReference
        if btRef != None && !btRef.IsDisabled()
            btRef.DisableNoWait()
        endif
        btIdx += 1
    endwhile

    if extDoor != None
        if extDoor.IsDisabled()
            extDoor.EnableNoWait()
        endif
        if extDoor.Is3DLoaded()
            if extDoor.IsLocked()
                extDoor.Lock(false, false)
            endif
            extDoor.SetPosition(-96792.0, 94044.0, 7650.0)
            extDoor.SetAngle(0.0, 0.0, 90.0)
        endif
    endif
    if extFT != None
        if extFT.IsDisabled()
            extFT.EnableNoWait()
        endif
        if extFT.Is3DLoaded()
            extFT.SetPosition(-95050.0, 94300.0, 7610.0)
            extFT.SetAngle(0.0, 0.0, 90.0)
        endif
    endif
    if newMapMarker != None
        if newMapMarker.Is3DLoaded()
            newMapMarker.SetPosition(-95400.0, 94300.0, 7673.0)
            newMapMarker.SetAngle(0.0, 0.0, 0.0)
        endif
        if Self.GetStage() >= 15
            if newMapMarker.IsDisabled()
                newMapMarker.EnableNoWait()
            endif
            if bunkerVisited
                if !mapMarkerFastTravelEnabled
                    mapMarkerFastTravelEnabled = true
                    mapMarkerShown = true
                    if !newMapMarker.CanFastTravelToMarker()
                        newMapMarker.AddToMap(true)
                        newMapMarker.EnableFastTravel(true)
                        Game.RewardPlayerXP(25, false)
                    endif
                endif
            elseif !mapMarkerShown
                mapMarkerShown = true
                if !newMapMarker.IsMapMarkerVisible()
                    newMapMarker.AddToMap(false)
                endif
            endif
        endif
    endif
    if jacoren != None
        if jacoren.IsDisabled()
            jacoren.EnableNoWait()
        endif
        if jacoren.Is3DLoaded()
            if jacoren.IsDead()
                jacoren.Resurrect()
            endif
            Quest q2Check = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as Quest
            Quest q3Check = Game.GetFormFromFile(0x00006002, "Vault13Chronicles.esp") as Quest
            Scene act2RetSceneCheck = Game.GetFormFromFile(0x00005101, "Vault13Chronicles.esp") as Scene
            bool inWaterPlantEvent = false
            int q3CheckStg = 0
            if q3Check != None
                q3CheckStg = q3Check.GetStage()
            endif
            if q2Check != None
                int q2Stg = q2Check.GetStage()
                if q2Stg == 35 || q2Stg == 38 || (q2Stg >= 40 && q3CheckStg < 15 && player != None && player.GetPositionZ() < -250.0)
                    inWaterPlantEvent = true
                endif
            endif
            if act2RetSceneCheck != None && act2RetSceneCheck.IsPlaying()
                inWaterPlantEvent = true
            endif
            int q1StgCheck = Self.GetStage()
            if q1StgCheck == 35 || q1StgCheck == 38 || hydroCoreWalkActive
                inWaterPlantEvent = true
            endif
            if !inWaterPlantEvent
                float jdx = jacoren.GetPositionX() - (-3090.0)
                float jdy = jacoren.GetPositionY() - (-4540.0)
                if (jdx * jdx + jdy * jdy) > 250000.0
                    jacoren.SetPosition(-3090.0, -4540.0, -16.0)
                    jacoren.SetAngle(0.0, 0.0, 180.0)
                endif
            endif
        endif
    endif
    ObjectReference oldBp = Game.GetFormFromFile(0x00020174, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference newBp = Game.GetFormFromFile(0x00002135, "Vault13Chronicles.esp") as ObjectReference
    if newBp != None
        if oldBp != None && !oldBp.IsDisabled()
            oldBp.DisableNoWait()
        endif
        if newBp.IsDisabled()
            newBp.EnableNoWait()
        endif
    endif
    ObjectReference winGlass = Game.GetFormFromFile(0x00002136, "Vault13Chronicles.esp") as ObjectReference
    if winGlass != None && winGlass.IsDisabled()
        winGlass.EnableNoWait()
    endif
    Quest q2ResCheck = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as Quest
    Quest q3ResCheck = Game.GetFormFromFile(0x00006002, "Vault13Chronicles.esp") as Quest
    int q2ResStg = 0
    if q2ResCheck != None
        q2ResStg = q2ResCheck.GetStage()
    endif
    int q3ResStg = 0
    if q3ResCheck != None
        q3ResStg = q3ResCheck.GetStage()
    endif
    bool act2MovesTrio = (q2ResStg >= 15 && q3ResStg < 20)
    bool act2MovesCalvin = (q2ResStg >= 30 && q3ResStg < 20)

    float[] resX = new float[8]
    float[] resY = new float[8]
    float[] resZ = new float[8]
    float[] resAng = new float[8]
    resX[0] = -3150.0
    resY[0] = -3650.0
    resZ[0] = -144.0
    resAng[0] = 180.0
    resX[1] = -2450.0
    resY[1] = -4020.0
    resZ[1] = -272.0
    resAng[1] = 302.5
    resX[2] = -1680.0
    resY[2] = -3960.0
    resZ[2] = -272.0
    resAng[2] = 176.5
    resX[3] = -1920.0
    resY[3] = -4740.0
    resZ[3] = -272.0
    resAng[3] = 0.0
    resX[4] = -1050.0
    resY[4] = -3960.0
    resZ[4] = -272.0
    resAng[4] = 180.0
    resX[5] = -520.0
    resY[5] = -4312.0
    resZ[5] = -272.0
    resAng[5] = 240.0
    resX[6] = -2153.8
    resY[6] = -4696.1
    resZ[6] = -527.3
    resAng[6] = 0.0
    resX[7] = -1960.0
    resY[7] = -4480.0
    resZ[7] = -528.0
    resAng[7] = 325.0

    int npcIdx = 0
    while npcIdx < 8
        Actor v13Npc = Game.GetFormFromFile(0x00002150 + npcIdx, "Vault13Chronicles.esp") as Actor
        if v13Npc != None
            if v13Npc.IsDisabled()
                v13Npc.EnableNoWait()
            endif
            if v13Npc.Is3DLoaded()
                if v13Npc.IsDead()
                    v13Npc.Resurrect()
                endif
                bool skipPosSync = false
                if act2MovesTrio && (npcIdx == 0 || npcIdx == 2 || npcIdx == 3)
                    skipPosSync = true
                elseif act2MovesCalvin && (npcIdx == 1 || npcIdx == 7)
                    skipPosSync = true
                endif
                if !skipPosSync
                    float rdx = v13Npc.GetPositionX() - resX[npcIdx]
                    float rdy = v13Npc.GetPositionY() - resY[npcIdx]
                    if (rdx * rdx + rdy * rdy) > 250000.0
                        v13Npc.SetPosition(resX[npcIdx], resY[npcIdx], resZ[npcIdx])
                        v13Npc.SetAngle(0.0, 0.0, resAng[npcIdx])
                    endif
                endif
            endif
        endif
        npcIdx += 1
    endwhile
    v13CorridorPopulated = true
    exteriorInitialized = true
    if mnemoTerm != None && mnemoTerm.IsDisabled()
        mnemoTerm.EnableNoWait()
    endif
    if v13Term != None && v13Term.IsDisabled()
        v13Term.EnableNoWait()
    endif
    if mapTerm1 != None && !mapTerm1.IsDisabled()
        if mapTerm1.Is3DLoaded()
            mapTerm1.SetPosition(850.0, -4220.0, -3000.0)
        endif
        mapTerm1.DisableNoWait()
    endif
    ObjectReference oldCaveDesk = Game.GetFormFromFile(0x00030405, "Vault13Chronicles.esp") as ObjectReference
    if oldCaveDesk != None && !oldCaveDesk.IsDisabled()
        if oldCaveDesk.Is3DLoaded()
            oldCaveDesk.SetPosition(850.0, -4220.0, -3000.0)
        endif
        oldCaveDesk.DisableNoWait()
    endif
    ObjectReference dupDoor350A = Game.GetFormFromFile(0x0000350A, "Vault13Chronicles.esp") as ObjectReference
    if dupDoor350A != None && !dupDoor350A.IsDisabled()
        if dupDoor350A.Is3DLoaded()
            dupDoor350A.SetPosition(-6400.0, 32940.0, -3000.0)
        endif
        dupDoor350A.DisableNoWait()
    endif
    if mapTerm2 != None && mapTerm2.IsDisabled()
        mapTerm2.EnableNoWait()
    endif
    SyncVault13ExpeditionDoors()
EndFunction

Function SetVault15State(bool abEnabled)
    v15StateInitialized = true
    ObjectReference garlChest = Game.GetFormFromFile(0x00002510, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference term15 = Game.GetFormFromFile(0x00002530, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference d2501 = Game.GetFormFromFile(0x00002501, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference d2503 = Game.GetFormFromFile(0x00002503, "Vault13Chronicles.esp") as ObjectReference
    Form colt6520 = Game.GetFormFromFile(0x00001102, "Vault13Chronicles.esp")

    int[] legacyActors = new int[7]
    legacyActors[0] = 0x00002511
    legacyActors[1] = 0x00002512
    legacyActors[2] = 0x00002520
    legacyActors[3] = 0x00002521
    legacyActors[4] = 0x00002522
    legacyActors[5] = 0x00002523
    legacyActors[6] = 0x00002524
    int lIdx = 0
    while lIdx < 7
        ObjectReference legRef = Game.GetFormFromFile(legacyActors[lIdx], "Vault13Chronicles.esp") as ObjectReference
        if legRef != None && !legRef.IsDisabled()
            legRef.Disable(false)
        endif
        lIdx += 1
    endwhile

    int[] oldV81Refs = new int[5]
    oldV81Refs[0] = 0x0004008B
    oldV81Refs[1] = 0x0004008C
    oldV81Refs[2] = 0x0004008D
    oldV81Refs[3] = 0x00040314
    oldV81Refs[4] = 0x00040315
    int v81Idx = 0
    while v81Idx < 5
        ObjectReference oldRef = Game.GetFormFromFile(oldV81Refs[v81Idx], "Vault13Chronicles.esp") as ObjectReference
        if oldRef != None && !oldRef.IsDisabled()
            oldRef.Disable(false)
        endif
        v81Idx += 1
    endwhile

    int[] restoreShiftedRefs = new int[16]
    restoreShiftedRefs[0] = 0x000409E3
    restoreShiftedRefs[1] = 0x00040F1A
    restoreShiftedRefs[2] = 0x00040F1B
    restoreShiftedRefs[3] = 0x000408BE
    restoreShiftedRefs[4] = 0x000409B6
    restoreShiftedRefs[5] = 0x00040955
    restoreShiftedRefs[6] = 0x00040956
    restoreShiftedRefs[7] = 0x00040E2A
    restoreShiftedRefs[8] = 0x000407FA
    restoreShiftedRefs[9] = 0x000409B1
    restoreShiftedRefs[10] = 0x000409B2
    restoreShiftedRefs[11] = 0x00040080
    restoreShiftedRefs[12] = 0x00040081
    restoreShiftedRefs[13] = 0x00040097
    restoreShiftedRefs[14] = 0x00040953
    restoreShiftedRefs[15] = 0x00040954
    int rsIdx = 0
    while rsIdx < 16
        ObjectReference rsRef = Game.GetFormFromFile(restoreShiftedRefs[rsIdx], "Vault13Chronicles.esp") as ObjectReference
        if rsRef != None && rsRef.IsDisabled()
            rsRef.Enable(false)
        endif
        rsIdx += 1
    endwhile

    int[] extraLootRefs = new int[4]
    extraLootRefs[0] = 0x0004025F
    extraLootRefs[1] = 0x000401A0
    extraLootRefs[2] = 0x0004016C
    extraLootRefs[3] = 0x000400AC
    int elIdx = 0
    while elIdx < 4
        ObjectReference elRef = Game.GetFormFromFile(extraLootRefs[elIdx], "Vault13Chronicles.esp") as ObjectReference
        if elRef != None
            if abEnabled
                if elRef.IsDisabled()
                    elRef.Enable(false)
                endif
            else
                if !elRef.IsDisabled()
                    elRef.Disable(false)
                endif
            endif
        endif
        elIdx += 1
    endwhile

    if abEnabled
        if d2501 != None
            if d2501.IsDisabled()
                d2501.Enable(false)
            endif
            if d2501.IsLocked()
                d2501.Lock(false, false)
            endif
        endif
        if d2503 != None
            if d2503.IsDisabled()
                d2503.Enable(false)
            endif
            if d2503.IsLocked()
                d2503.Lock(false, false)
            endif
            if d2503.GetPositionX() > 8550.0
                d2503.SetPosition(8534.855, -11222.446, -256.0)
                d2503.SetAngle(0.0, 0.0, 269.0)
            endif
        endif
        if garlChest != None && garlChest.IsDisabled()
            garlChest.Enable(false)
        endif
        if term15 != None && term15.IsDisabled()
            term15.Enable(false)
        endif

        int tIdx = 0
        while tIdx < 8
            ObjectReference routeTerm = Game.GetFormFromFile(0x00002531 + tIdx, "Vault13Chronicles.esp") as ObjectReference
            if routeTerm != None && routeTerm.IsDisabled()
                routeTerm.Enable(false)
            endif
            tIdx += 1
        endwhile

        int cIdx = 0
        while cIdx < 9
            ObjectReference routeCont = Game.GetFormFromFile(0x00002570 + cIdx, "Vault13Chronicles.esp") as ObjectReference
            if routeCont != None
                if routeCont.IsDisabled()
                    routeCont.Enable(false)
                endif
                if cIdx == 0
                    if routeCont.GetPositionX() < 5625.0
                        routeCont.SetPosition(5640.0, -5390.0, -511.0)
                        routeCont.SetAngle(0.0, 0.0, 90.0)
                    endif
                    Form razloNoteWrong = Game.GetFormFromFile(0x00001146, "Vault13Chronicles.esp")
                    if razloNoteWrong != None && routeCont.GetItemCount(razloNoteWrong) > 0
                        routeCont.RemoveItem(razloNoteWrong, routeCont.GetItemCount(razloNoteWrong), true, None)
                    endif
                endif
            endif
            cIdx += 1
        endwhile

        ObjectReference d2580 = Game.GetFormFromFile(0x00002580, "Vault13Chronicles.esp") as ObjectReference
        if d2580 != None
            if d2580.IsDisabled()
                d2580.Enable(false)
            endif
            if v15BarracksDoorsOpened
                d2580.Lock(false, false)
                d2580.SetOpen(true)
            else
                d2580.SetOpen(false)
                d2580.SetLockLevel(253)
                d2580.Lock(true, false)
            endif
        endif
        ObjectReference d2581 = Game.GetFormFromFile(0x00002581, "Vault13Chronicles.esp") as ObjectReference
        if d2581 != None
            if d2581.IsDisabled()
                d2581.Enable(false)
            endif
            if v15BarracksDoorsOpened
                d2581.Lock(false, false)
                d2581.SetOpen(true)
            else
                d2581.SetOpen(false)
                d2581.SetLockLevel(253)
                d2581.Lock(true, false)
            endif
        endif
        ObjectReference d2582 = Game.GetFormFromFile(0x00002582, "Vault13Chronicles.esp") as ObjectReference
        if d2582 != None
            if d2582.IsDisabled()
                d2582.Enable(false)
            endif
            if v15BarracksDoorsOpened
                d2582.Lock(false, false)
                d2582.SetOpen(true)
            else
                d2582.SetOpen(false)
                d2582.SetLockLevel(253)
                d2582.Lock(true, false)
            endif
        endif

        int propIdx = 0
        while propIdx < 4
            ObjectReference v15Prop = Game.GetFormFromFile(0x00002585 + propIdx, "Vault13Chronicles.esp") as ObjectReference
            if v15Prop != None
                if propIdx == 0
                    if !v15Prop.IsDisabled()
                        v15Prop.Disable(false)
                    endif
                else
                    if v15Prop.IsDisabled()
                        v15Prop.Enable(false)
                    endif
                endif
            endif
            propIdx += 1
        endwhile

        EnsureExplorerEdCorpseDead()
        ObjectReference edNoteDeskInit = Game.GetFormFromFile(0x0000258A, "Vault13Chronicles.esp") as ObjectReference
        if edNoteDeskInit != None && edNoteDeskInit.IsDisabled()
            edNoteDeskInit.Enable(false)
        endif

        int oldCIdx = 0
        while oldCIdx < 14
            Actor oldCreature = Game.GetFormFromFile(0x00002540 + oldCIdx, "Vault13Chronicles.esp") as Actor
            if oldCreature != None && !oldCreature.IsDisabled()
                oldCreature.StopCombat()
                oldCreature.Disable(false)
            endif
            oldCIdx += 1
        endwhile
        Actor oldScorp51 = Game.GetFormFromFile(0x00002551, "Vault13Chronicles.esp") as Actor
        if oldScorp51 != None && !oldScorp51.IsDisabled()
            oldScorp51.StopCombat()
            oldScorp51.Disable(false)
        endif

        int dcIdx = 0
        while dcIdx < 24
            Actor dirtCreature = Game.GetFormFromFile(0x00002590 + dcIdx, "Vault13Chronicles.esp") as Actor
            if dirtCreature != None && !dirtCreature.IsDisabled()
                dirtCreature.StopCombat()
                dirtCreature.Disable(false)
            endif
            dcIdx += 1
        endwhile

        int kIdx = 0
        while kIdx < 12
            Actor khanEnemy = Game.GetFormFromFile(0x0000254E + kIdx, "Vault13Chronicles.esp") as Actor
            if khanEnemy != None && (0x0000254E + kIdx) != 0x00002551 && khanEnemy.IsDisabled()
                khanEnemy.Enable(false)
            endif
            kIdx += 1
        endwhile

        int vcOldIdx = 0
        while vcOldIdx < 20
            Actor vOldCreature = Game.GetFormFromFile(0x000025B0 + vcOldIdx, "Vault13Chronicles.esp") as Actor
            if vOldCreature != None && !vOldCreature.IsDisabled()
                vOldCreature.StopCombat()
                vOldCreature.Disable(false)
            endif
            vcOldIdx += 1
        endwhile

        int vcIdx = 0
        while vcIdx < 20
            Actor vCreature = Game.GetFormFromFile(0x000025D0 + vcIdx, "Vault13Chronicles.esp") as Actor
            if vCreature != None && vCreature.IsDisabled()
                vCreature.Enable(false)
            endif
            vcIdx += 1
        endwhile

        Actor garl = Game.GetFormFromFile(0x00002559, "Vault13Chronicles.esp") as Actor
        if garl != None && !garl.IsDead() && colt6520 != None
            if garl.GetItemCount(colt6520) > 1
                garl.RemoveItem(colt6520, garl.GetItemCount(colt6520) - 1, true, None)
            endif
            if garl.GetItemCount(colt6520) > 0 && !garl.IsEquipped(colt6520)
                garl.EquipItem(colt6520, false, true)
            endif
        endif
    endif
EndFunction

Function EnsureVault15KhansHostile()
    bVault15KhansHostile = true
    bVault15KhansTruce = false
    Faction raiderFact = Game.GetFormFromFile(0x0001CBED, "Fallout4.esm") as Faction
    Faction playerFact = Game.GetFormFromFile(0x0001C21C, "Fallout4.esm") as Faction
    ActorValue aggrAV = Game.GetAggressionAV()
    ActorValue confAV = Game.GetConfidenceAV()
    int kIdx = 0
    while kIdx < 12
        int kFid = 0x0000254E + kIdx
        if kFid != 0x00002551
            Actor kAct = Game.GetFormFromFile(kFid, "Vault13Chronicles.esp") as Actor
            if kAct != None && !kAct.IsDead() && !kAct.IsDisabled()
                if playerFact != None && kAct.IsInFaction(playerFact)
                    kAct.RemoveFromFaction(playerFact)
                endif
                if raiderFact != None && !kAct.IsInFaction(raiderFact)
                    kAct.AddToFaction(raiderFact)
                endif
                if aggrAV != None && kAct.GetValue(aggrAV) < 2.0
                    kAct.SetValue(aggrAV, 2.0)
                endif
                if confAV != None && kAct.GetValue(confAV) < 4.0
                    kAct.SetValue(confAV, 4.0)
                endif
                kAct.EvaluatePackage()
            endif
        endif
        kIdx += 1
    endwhile
EndFunction

Function TriggerVault15KhansHostile()
    bVault15KhansHostile = true
    bVault15KhansTruce = false
    Scene garlStopSc = Game.GetFormFromFile(0x000D7100, "Vault13Chronicles.esp") as Scene
    if garlStopSc != None && garlStopSc.IsPlaying()
        garlStopSc.Stop()
    endif
    Actor player = Game.GetPlayer()
    Faction raiderFact = Game.GetFormFromFile(0x0001CBED, "Fallout4.esm") as Faction
    ActorValue aggrAV = Game.GetAggressionAV()
    ActorValue confAV = Game.GetConfidenceAV()
    int kIdx = 0
    while kIdx < 12
        int kFid = 0x0000254E + kIdx
        if kFid != 0x00002551
            Actor kAct = Game.GetFormFromFile(kFid, "Vault13Chronicles.esp") as Actor
            if kAct != None && !kAct.IsDead()
                if raiderFact != None && !kAct.IsInFaction(raiderFact)
                    kAct.AddToFaction(raiderFact)
                endif
                if aggrAV != None
                    kAct.SetValue(aggrAV, 2.0)
                endif
                if confAV != None
                    kAct.SetValue(confAV, 4.0)
                endif
                kAct.EvaluatePackage()
                if player != None && !player.IsDead() && !kAct.IsDisabled() && !kAct.IsInCombat()
                    kAct.StartCombat(player)
                endif
            endif
        endif
        kIdx += 1
    endwhile
EndFunction

Function EnsureExplorerEdCorpseDead()
    ObjectReference dupMedkit = Game.GetFormFromFile(0x00002578, "Vault13Chronicles.esp") as ObjectReference
    if dupMedkit != None && !dupMedkit.IsDisabled()
        dupMedkit.DisableNoWait()
    endif
    ObjectReference floatMedkit = Game.GetFormFromFile(0x00040314, "Vault13Chronicles.esp") as ObjectReference
    if floatMedkit != None && !floatMedkit.IsDisabled()
        floatMedkit.DisableNoWait()
    endif
    Actor edCorpse = Game.GetFormFromFile(0x00002589, "Vault13Chronicles.esp") as Actor
    if edCorpse == None
        return
    endif
    if edCorpse.IsDisabled()
        edCorpse.Enable(false)
    endif
    Form edNote = Game.GetFormFromFile(0x00001147, "Vault13Chronicles.esp")
    if edNote != None && edCorpse.GetItemCount(edNote) > 0
        edCorpse.RemoveItem(edNote, edCorpse.GetItemCount(edNote), true, None)
    endif
    Form v13SuitPlayable = Game.GetFormFromFile(0x00001307, "Vault13Chronicles.esp")
    if v13SuitPlayable != None && edCorpse.GetItemCount(v13SuitPlayable) > 0
        edCorpse.RemoveItem(v13SuitPlayable, edCorpse.GetItemCount(v13SuitPlayable), true, None)
    endif
    Form v13SuitEdNP = Game.GetFormFromFile(0x00001308, "Vault13Chronicles.esp")
    if !edCorpse.Is3DLoaded()
        return
    endif
    if !edCorpse.IsDead() || !bEdCorpseRagdollFixedV11
        if edCorpse.IsDead()
            edCorpse.Resurrect()
            Utility.Wait(0.1)
        endif
        if v13SuitEdNP != None
            if edCorpse.GetItemCount(v13SuitEdNP) == 0
                edCorpse.AddItem(v13SuitEdNP, 1, true)
            endif
            if !edCorpse.IsEquipped(v13SuitEdNP)
                edCorpse.EquipItem(v13SuitEdNP, true, true)
            endif
        endif
        ActorValue aggrAV = Game.GetAggressionAV()
        ActorValue confAV = Game.GetConfidenceAV()
        if aggrAV != None
            edCorpse.SetValue(aggrAV, 0.0)
        endif
        if confAV != None
            edCorpse.SetValue(confAV, 0.0)
        endif
        Faction playerFact = Game.GetFormFromFile(0x0001C21C, "Fallout4.esm") as Faction
        if playerFact != None && !edCorpse.IsInFaction(playerFact)
            edCorpse.AddToFaction(playerFact)
        endif
        edCorpse.StopCombat()
        edCorpse.StopCombatAlarm()
        edCorpse.SetPosition(5710.0, -5365.0, -490.0)
        edCorpse.SetAngle(0.0, 0.0, 126.0)
        Utility.Wait(0.05)
        edCorpse.KillSilent(None)
        if !edCorpse.IsDead()
            edCorpse.KillEssential(None)
        endif
        Utility.Wait(0.1)
        edCorpse.ApplyHavokImpulse(0.6, 0.8, -0.2, 22.0)
        bEdCorpseRagdollFixedV11 = true
    endif
EndFunction

Function UpdateVault15RouteAndCombat()
    Actor player = Game.GetPlayer()
    if player == None
        return
    endif
    EnsureExplorerEdCorpseDead()
    Cell v15Cell = Game.GetFormFromFile(0x00002500, "Vault13Chronicles.esp") as Cell
    if v15Cell == None || player.GetParentCell() != v15Cell
        v15CellRefreshed = false
        return
    endif
    if !v15StateInitialized
        SetVault15State(true)
    endif
    EnsureVault15KhansHostile()

    ObjectReference edBagLive = Game.GetFormFromFile(0x00002570, "Vault13Chronicles.esp") as ObjectReference
    if edBagLive != None && edBagLive.GetPositionX() < 5625.0
        if edBagLive.IsDisabled()
            edBagLive.Enable(false)
        endif
        edBagLive.SetPosition(5640.0, -5390.0, -511.0)
        edBagLive.SetAngle(0.0, 0.0, 90.0)
    endif
    ObjectReference edSkelLive = Game.GetFormFromFile(0x00002585, "Vault13Chronicles.esp") as ObjectReference
    if edSkelLive != None && !edSkelLive.IsDisabled()
        edSkelLive.Disable(false)
    endif
    ObjectReference edNoteDeskLive = Game.GetFormFromFile(0x0000258A, "Vault13Chronicles.esp") as ObjectReference
    if edNoteDeskLive != None && edNoteDeskLive.IsDisabled()
        edNoteDeskLive.Enable(false)
    endif
    ObjectReference ianChestLive = Game.GetFormFromFile(0x00002573, "Vault13Chronicles.esp") as ObjectReference
    if ianChestLive != None && (ianChestLive.GetPositionX() > 5890.0 || ianChestLive.GetPositionY() < -8480.0)
        ianChestLive.SetPosition(5880.0, -8430.0, -640.0)
        ianChestLive.SetAngle(0.0, 0.0, 90.0)
    endif
    ObjectReference c71Live = Game.GetFormFromFile(0x00002571, "Vault13Chronicles.esp") as ObjectReference
    if c71Live != None && c71Live.GetPositionX() < 3770.0
        c71Live.SetPosition(3795.0, -4965.0, -768.0)
        c71Live.SetAngle(0.0, 0.0, 180.0)
    endif
    ObjectReference c75Live = Game.GetFormFromFile(0x00002575, "Vault13Chronicles.esp") as ObjectReference
    if c75Live != None && c75Live.GetPositionX() < 7010.0
        c75Live.SetPosition(7045.0, -8485.0, -392.0)
        c75Live.SetAngle(0.0, 0.0, 0.0)
    endif
    ObjectReference c76Live = Game.GetFormFromFile(0x00002576, "Vault13Chronicles.esp") as ObjectReference
    if c76Live != None && c76Live.GetPositionY() < -10110.0
        c76Live.SetPosition(6442.0, -10080.0, -384.0)
        c76Live.SetAngle(0.0, 0.0, 90.0)
    endif
    ObjectReference catwalkCor9E3 = Game.GetFormFromFile(0x000409E3, "Vault13Chronicles.esp") as ObjectReference
    if catwalkCor9E3 != None && catwalkCor9E3.IsDisabled()
        SetVault15State(true)
    endif
    ObjectReference dupTermE2A = Game.GetFormFromFile(0x00040E2A, "Vault13Chronicles.esp") as ObjectReference
    if dupTermE2A != None && dupTermE2A.IsDisabled()
        dupTermE2A.Enable(false)
    endif
    ObjectReference barracksTerm = Game.GetFormFromFile(0x00002536, "Vault13Chronicles.esp") as ObjectReference
    if !v15BarracksTermLockApplied
        v15BarracksTermLockApplied = true
        if barracksTerm != None
            if barracksTerm.IsDisabled()
                barracksTerm.Enable(false)
            endif
            barracksTerm.SetLockLevel(25)
            barracksTerm.Lock(true, false)
        endif
    elseif !v15BarracksDoorsOpened && barracksTerm != None && !barracksTerm.IsLocked()
        UnlockAndOpenVault15BarracksDoors()
    endif
    if !v15BarracksDoorsOpened
        ObjectReference d80Lock = Game.GetFormFromFile(0x00002580, "Vault13Chronicles.esp") as ObjectReference
        if d80Lock != None
            d80Lock.SetOpen(false)
            if !d80Lock.IsLocked()
                d80Lock.SetLockLevel(253)
                d80Lock.Lock(true, false)
            endif
        endif
        ObjectReference d81Lock = Game.GetFormFromFile(0x00002581, "Vault13Chronicles.esp") as ObjectReference
        if d81Lock != None
            d81Lock.SetOpen(false)
            if !d81Lock.IsLocked()
                d81Lock.SetLockLevel(253)
                d81Lock.Lock(true, false)
            endif
        endif
        ObjectReference d82Lock = Game.GetFormFromFile(0x00002582, "Vault13Chronicles.esp") as ObjectReference
        if d82Lock != None
            d82Lock.SetOpen(false)
            if !d82Lock.IsLocked()
                d82Lock.SetLockLevel(253)
                d82Lock.Lock(true, false)
            endif
        endif
    endif

    if !v15CellRefreshed
        v15CellRefreshed = true
        RegisterPlayerEvents()
        EnsureExplorerEdCorpseDead()
        ObjectReference d83 = Game.GetFormFromFile(0x00002583, "Vault13Chronicles.esp") as ObjectReference
        if d83 != None
            if d83.IsDisabled()
                d83.Enable(false)
            endif
            if d83.IsLocked()
                d83.Lock(false, false)
            endif
            if player.GetPositionY() > -8700.0
                d83.SetOpen(false)
            endif
        endif
        int kSnapIdx = 0
        while kSnapIdx < 12
            int kSnapFid = 0x0000254E + kSnapIdx
            Actor kActor = Game.GetFormFromFile(kSnapFid, "Vault13Chronicles.esp") as Actor
            if kActor != None && !kActor.IsDead()
                if kSnapFid == 0x00002553 && kActor.GetPositionX() > 6460.0 && kActor.GetPositionX() < 6540.0 && kActor.GetPositionY() < -10250.0 && kActor.GetPositionY() > -10320.0
                    kActor.SetPosition(7536.0, -10291.5, -383.6)
                elseif kSnapFid == 0x00002556 && kActor.GetPositionX() > 7540.0 && kActor.GetPositionX() < 7620.0 && kActor.GetPositionY() < -10850.0 && kActor.GetPositionY() > -10930.0
                    kActor.SetPosition(7676.6, -11320.9, -255.9)
                endif
                kActor.EvaluatePackage()
            endif
            kSnapIdx += 1
        endwhile
        ActorValue avSpeedMult = Game.GetFormFromFile(0x000002DA, "Fallout4.esm") as ActorValue
        int rIdx = 0
        while rIdx < 20
            int rFid = 0x000025D0 + rIdx
            Actor rCreature = Game.GetFormFromFile(rFid, "Vault13Chronicles.esp") as Actor
            if rCreature != None && !rCreature.IsDead()
                if rCreature.IsDisabled() && rFid < 0x000025DD
                    rCreature.Enable(false)
                endif
                if avSpeedMult != None && rCreature.GetValue(avSpeedMult) < 95.0
                    rCreature.SetValue(avSpeedMult, 100.0)
                endif
                rCreature.EvaluatePackage()
            endif
            rIdx += 1
        endwhile
    endif

    int cCleanIdx = 0
    while cCleanIdx < 20
        int cCleanFid = 0x000025D0 + cCleanIdx
        Actor cLive = Game.GetFormFromFile(cCleanFid, "Vault13Chronicles.esp") as Actor
        if cLive != None && !cLive.IsDead() && !cLive.IsDisabled()
            if cCleanFid >= 0x000025DD && cCleanFid <= 0x000025E3
                cLive.StopCombat()
                cLive.Disable(false)
            endif
        endif
        cCleanIdx += 1
    endwhile

    float py = player.GetPositionY()

    if py > -8700.0
        ObjectReference d83Hold = Game.GetFormFromFile(0x00002583, "Vault13Chronicles.esp") as ObjectReference
        if d83Hold != None && player.GetDistance(d83Hold) > 220.0
            d83Hold.SetOpen(false)
        endif
    endif

    if py > -10050.0
        if !v15BarracksDoorsOpened
            ObjectReference d80Hold = Game.GetFormFromFile(0x00002580, "Vault13Chronicles.esp") as ObjectReference
            if d80Hold != None && player.GetDistance(d80Hold) > 220.0
                d80Hold.SetOpen(false)
            endif
            ObjectReference d81Hold = Game.GetFormFromFile(0x00002581, "Vault13Chronicles.esp") as ObjectReference
            if d81Hold != None && player.GetDistance(d81Hold) > 220.0
                d81Hold.SetOpen(false)
            endif
        endif
    endif

    if py > -11420.0
        if !v15BarracksDoorsOpened
            ObjectReference d82Hold = Game.GetFormFromFile(0x00002582, "Vault13Chronicles.esp") as ObjectReference
            if d82Hold != None && player.GetDistance(d82Hold) > 220.0
                d82Hold.SetOpen(false)
            endif
        endif
    endif

    if !v15BannerShown && py < -8825.0
        if !Utility.IsInMenuMode()
            v15BannerShown = true
            Debug.Notification("[Refugio 15 - Diciembre de 2161] Has entrado en los niveles subterráneos del Refugio 15.")
        endif
    endif

    ObjectReference exitDoor2503 = Game.GetFormFromFile(0x00002503, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference entryDoor2501 = Game.GetFormFromFile(0x00002501, "Vault13Chronicles.esp") as ObjectReference
    if exitDoor2503 != None && exitDoor2503.GetPositionX() > 8550.0
        exitDoor2503.SetPosition(8534.855, -11222.446, -256.0)
        exitDoor2503.SetAngle(0.0, 0.0, 269.0)
    endif
    bool nearExitDoor = false
    if (exitDoor2503 != None && player.GetDistance(exitDoor2503) < 380.0) || (entryDoor2501 != None && player.GetDistance(entryDoor2501) < 380.0)
        nearExitDoor = true
        int stopKIdx = 0
        while stopKIdx < 12
            Actor stopKhan = Game.GetFormFromFile(0x0000254E + stopKIdx, "Vault13Chronicles.esp") as Actor
            if stopKhan != None && !stopKhan.IsDead() && stopKhan.IsInCombat() && player.GetDistance(stopKhan) > 260.0
                stopKhan.StopCombat()
            endif
            stopKIdx += 1
        endwhile
        int stopCIdx = 0
        while stopCIdx < 20
            Actor stopCreat = Game.GetFormFromFile(0x000025D0 + stopCIdx, "Vault13Chronicles.esp") as Actor
            if stopCreat != None && !stopCreat.IsDead() && stopCreat.IsInCombat() && player.GetDistance(stopCreat) > 260.0
                stopCreat.StopCombat()
            endif
            stopCIdx += 1
        endwhile
    endif

    if !player.IsSneaking() && !nearExitDoor && Self.GetStage() < 30
        float pz = player.GetPositionZ()
        int kIdx = 0
        while kIdx < 12 && bVault15KhansHostile && !bVault15KhansTruce
            int kFid = 0x0000254E + kIdx
            bool allowKhanCombat = true
            if kFid == 0x00002551
                allowKhanCombat = false
            elseif kFid >= 0x00002552 && kFid <= 0x00002556 && py > -8825.0
                allowKhanCombat = false
            elseif kFid >= 0x00002557 && !v15BarracksDoorsOpened && py > -11420.0
                allowKhanCombat = false
            endif
            if allowKhanCombat
                Actor enemy = Game.GetFormFromFile(kFid, "Vault13Chronicles.esp") as Actor
                if enemy != None && !enemy.IsDead() && !enemy.IsDisabled() && !enemy.IsInCombat()
                    float dist = player.GetDistance(enemy)
                    if dist < 1100.0
                        float dz = pz - enemy.GetPositionZ()
                        if dz < 0.0
                            dz = -dz
                        endif
                        if dz < 140.0 && (dist < 420.0 || player.HasDetectionLOS(enemy) || enemy.HasDetectionLOS(player))
                            enemy.EvaluatePackage()
                            enemy.StartCombat(player)
                        endif
                    endif
                endif
            endif
            kIdx += 1
        endwhile
        int vcIdx = 0
        while vcIdx < 20
            Actor cEnemy = Game.GetFormFromFile(0x000025D0 + vcIdx, "Vault13Chronicles.esp") as Actor
            if cEnemy != None && !cEnemy.IsDead() && !cEnemy.IsDisabled() && cEnemy.Is3DLoaded()
                float cDist = player.GetDistance(cEnemy)
                if !cEnemy.IsInCombat() && cDist < 950.0
                    float cdz = pz - cEnemy.GetPositionZ()
                    if cdz < 0.0
                        cdz = -cdz
                    endif
                    if cdz < 175.0 && (cDist < 420.0 || player.HasDetectionLOS(cEnemy) || cEnemy.HasDetectionLOS(player))
                        cEnemy.EvaluatePackage()
                        cEnemy.StartCombat(player)
                    endif
                endif
            endif
            vcIdx += 1
        endwhile
    endif
EndFunction

Function DeduplicateV13Items()
    Actor player = Game.GetPlayer()
    if player == None
        return
    endif
    int[] weapIDs = new int[6]
    weapIDs[0] = 0x00001102
    weapIDs[1] = 0x00001105
    weapIDs[2] = 0x00001108
    weapIDs[3] = 0x0000110B
    weapIDs[4] = 0x0000110E
    weapIDs[5] = 0x00001117
    int i = 0
    while i < 6
        Form w = Game.GetFormFromFile(weapIDs[i], "Vault13Chronicles.esp")
        if w != None && player.GetItemCount(w) > 1
            player.RemoveItem(w, player.GetItemCount(w) - 1, true, None)
        endif
        i += 1
    endwhile

    int[] itemIDs = new int[5]
    itemIDs[0] = 0x00001110
    itemIDs[1] = 0x00001112
    itemIDs[2] = 0x00001113
    itemIDs[3] = 0x00001114
    itemIDs[4] = 0x00001115
    int[] qIDs = new int[5]
    qIDs[0] = 0x00004000
    qIDs[1] = 0x00005000
    qIDs[2] = 0x00006002
    qIDs[3] = 0x00007000
    qIDs[4] = 0x00008000
    int[] chestIDs = new int[5]
    chestIDs[0] = 0x00002510
    chestIDs[1] = 0x00002A10
    chestIDs[2] = 0x00002B10
    chestIDs[3] = 0x00002C10
    chestIDs[4] = 0x00002D10
    int j = 0
    while j < 5
        Form c = Game.GetFormFromFile(itemIDs[j], "Vault13Chronicles.esp")
        Quest q = Game.GetFormFromFile(qIDs[j], "Vault13Chronicles.esp") as Quest
        Quest qAct5Check = Game.GetFormFromFile(0x00008000, "Vault13Chronicles.esp") as Quest
        ObjectReference ch = Game.GetFormFromFile(chestIDs[j], "Vault13Chronicles.esp") as ObjectReference
        if c != None
            bool shouldRemoveRelic = (q != None && q.GetStage() >= 40)
            if j == 2
                ; Keep Vree's Sterility Autopsy Holodisk (0x00001113) in player inventory until Act V (The Cathedral) is completed!
                shouldRemoveRelic = (qAct5Check != None && qAct5Check.GetStage() >= 40)
            endif
            if shouldRemoveRelic
                if player.GetItemCount(c) > 0
                    player.RemoveItem(c, player.GetItemCount(c), true, None)
                endif
                if ch != None && ch.GetItemCount(c) > 0
                    ch.RemoveItem(c, ch.GetItemCount(c), true, None)
                endif
            else
                if player.GetItemCount(c) > 1
                    player.RemoveItem(c, player.GetItemCount(c) - 1, true, None)
                endif
                if player.GetItemCount(c) > 0 && ch != None && ch.GetItemCount(c) > 0
                    ch.RemoveItem(c, ch.GetItemCount(c), true, None)
                endif
            endif
        endif
        j += 1
    endwhile

    Form razloBook = Game.GetFormFromFile(0x00001146, "Vault13Chronicles.esp")
    if razloBook != None && player.GetItemCount(razloBook) > 1
        player.RemoveItem(razloBook, player.GetItemCount(razloBook) - 1, true, None)
    endif
EndFunction

Function GiveVault13StarterGear()
    if suitGiven
        return
    endif
    suitGiven = true
    Actor player = Game.GetPlayer()
    if player == None
        suitGiven = false
        return
    endif
    Form v13Suit = Game.GetFormFromFile(0x00001307, "Vault13Chronicles.esp")
    Form stimpak = Game.GetFormFromFile(0x00023736, "Fallout4.esm")
    if v13Suit != None && player.GetItemCount(v13Suit) == 0
        player.AddItem(v13Suit, 1, false)
    endif
    if stimpak != None
        player.AddItem(stimpak, 2, false)
    endif
    Debug.Notification("[Refugio 13 - 5 Dic 2161] Mono blindado del Refugio 13 y raciones de campaña entregados.")
EndFunction

Function GiveAct1CompletionRewards()
    if rewardsGiven
        return
    endif
    rewardsGiven = true
    Actor player = Game.GetPlayer()
    Form hydroLog = Game.GetFormFromFile(0x00001110, "Vault13Chronicles.esp")
    Form colt6520 = Game.GetFormFromFile(0x00001102, "Vault13Chronicles.esp")
    Actor garl = Game.GetFormFromFile(0x00002559, "Vault13Chronicles.esp") as Actor
    ObjectReference garlChest = Game.GetFormFromFile(0x00002510, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference relicDisplay1 = Game.GetFormFromFile(0x00002031, "Vault13Chronicles.esp") as ObjectReference
    Form caps = Game.GetFormFromFile(0x0000000F, "Fallout4.esm")
    Form stimpak = Game.GetFormFromFile(0x00023736, "Fallout4.esm")
    Form ammo10mm = Game.GetFormFromFile(0x0001F276, "Fallout4.esm")

    if player != None
        if hydroLog != None && (hydroCoreAnalyzedInTerm || Self.GetStage() >= 40)
            if player.GetItemCount(hydroLog) > 0
                player.RemoveItem(hydroLog, player.GetItemCount(hydroLog), true, None)
            endif
            if garlChest != None && garlChest.GetItemCount(hydroLog) > 0
                garlChest.RemoveItem(hydroLog, garlChest.GetItemCount(hydroLog), true, None)
            endif
        endif
        if colt6520 != None
            if player.GetItemCount(colt6520) == 0
                if garl != None && garl.GetItemCount(colt6520) > 0
                    garl.RemoveItem(colt6520, 1, true, player)
                else
                    player.AddItem(colt6520, 1, false)
                endif
            endif
            if garl != None && garl.GetItemCount(colt6520) > 0
                garl.RemoveItem(colt6520, garl.GetItemCount(colt6520), true, None)
            endif
            if player.GetItemCount(colt6520) > 1
                player.RemoveItem(colt6520, player.GetItemCount(colt6520) - 1, true, None)
            endif
        endif
        if caps != None
            player.AddItem(caps, 500, false)
        endif
        if stimpak != None
            player.AddItem(stimpak, 4, false)
        endif
        if ammo10mm != None
            player.AddItem(ammo10mm, 60, false)
        endif
    endif

    if relicDisplay1 != None && relicDisplay1.IsDisabled()
        relicDisplay1.Enable(false)
    endif

    Game.RewardPlayerXP(400, false)
    Debug.Notification("[Crónicas del Refugio 13] Núcleo hidrologístico del Refugio 15 analizado. ¡Pistola Colt 6520 de 10 mm desbloqueada!")
EndFunction

Function ApplyV13Act1Stage(int auiStage)
    if auiStage < 15 || bApplyingAct1Stage
        return
    endif
    bApplyingAct1Stage = true

    if auiStage == 35 || auiStage == 38
        hydroCoreAnalyzedInTerm = true
        auiStage = 40
    endif

    if auiStage >= 20
        portalMenuClicked = true
        portalActivated = true
        bunkerVisited = true
    elseif auiStage == 16 && portalMenuClicked
        portalActivated = true
        bunkerVisited = true
    endif

    if auiStage == lastAppliedAct1Stage && introShown && exteriorInitialized
        if (auiStage == 15 || auiStage == 16) && portalMenuClicked == lastAppliedPortalClicked
            if (portalMenuClicked && Self.IsObjectiveDisplayed(16)) || (!portalMenuClicked && Self.IsObjectiveDisplayed(15))
                bApplyingAct1Stage = false
                return
            endif
        elseif auiStage == 30 && Self.IsObjectiveDisplayed(30)
            bApplyingAct1Stage = false
            return
        elseif auiStage >= 40 && auiStage < 45 && rewardsGiven && Self.IsCompleted()
            bApplyingAct1Stage = false
            return
        endif
    endif

    bool inDial = IsJacorenInDialogueOrScene()
    ForceAllAct1Aliases()

    if !exteriorInitialized && !inDial
        EnableMnemosyneAndVault13()
    elseif auiStage != lastAppliedAct1Stage
        SyncVault13ExpeditionDoors()
    endif

    if auiStage >= 15 && !introShown && !introCheckBusy
        introCheckBusy = true
        if !Utility.IsInMenuMode()
            introShown = true
            Message radioMsg = Game.GetFormFromFile(0x00001150, "Vault13Chronicles.esp") as Message
            if radioMsg != None
                radioMsg.Show(0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
            endif
        endif
        introCheckBusy = false
    endif

    if (auiStage == 15 || auiStage == 16) && !portalMenuClicked
        if Self.IsObjectiveDisplayed(16)
            Self.SetObjectiveDisplayed(16, false, false)
        endif
        if Self.IsObjectiveCompleted(15)
            Self.SetObjectiveCompleted(15, false)
        endif
        if !Self.IsObjectiveDisplayed(15)
            Self.SetObjectiveDisplayed(15, true, false)
            Self.SetActive(true)
        endif
    elseif (auiStage == 15 || auiStage == 16) && portalMenuClicked
        ForceQuestAlias(8, 0x00002003)
        if !Self.IsObjectiveCompleted(15)
            Self.SetObjectiveCompleted(15, true)
        endif
        if Self.IsObjectiveDisplayed(15)
            Self.SetObjectiveDisplayed(15, false, false)
        endif
        if !Self.IsObjectiveDisplayed(16)
            Self.SetObjectiveDisplayed(16, true, false)
            Self.SetActive(true)
        endif
    elseif auiStage >= 20 && auiStage < 30
        GiveVault13StarterGear()
        if !Self.IsObjectiveCompleted(15)
            Self.SetObjectiveCompleted(15, true)
        endif
        if !Self.IsObjectiveCompleted(16)
            Self.SetObjectiveCompleted(16, true)
        endif
        Actor p20 = Game.GetPlayer()
        WorldSpace v13W = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
        Cell v15C = Game.GetFormFromFile(0x00002500, "Vault13Chronicles.esp") as Cell
        bool leftV13 = (p20 != None && ((v13W != None && p20.GetWorldSpace() == v13W) || (v15C != None && p20.GetParentCell() == v15C)))
        lastAppliedLeftV13 = leftV13
        if leftV13
            if !Self.IsObjectiveCompleted(20)
                Self.SetObjectiveCompleted(20, true)
            endif
            if !Self.IsObjectiveDisplayed(21)
                Self.SetObjectiveDisplayed(21, true, false)
                Self.SetActive(true)
            endif
        else
            if !Self.IsObjectiveDisplayed(20) && !Self.IsObjectiveCompleted(20)
                Self.SetObjectiveDisplayed(20, true, false)
                Self.SetActive(true)
            elseif Self.IsObjectiveCompleted(20) && !Self.IsObjectiveDisplayed(21)
                Self.SetObjectiveDisplayed(21, true, false)
                Self.SetActive(true)
            endif
        endif
    elseif auiStage == 30
        if !Self.IsObjectiveCompleted(15)
            Self.SetObjectiveCompleted(15, true)
        endif
        if !Self.IsObjectiveCompleted(16)
            Self.SetObjectiveCompleted(16, true)
        endif
        if !Self.IsObjectiveCompleted(20)
            Self.SetObjectiveCompleted(20, true)
        endif
        if Self.IsObjectiveDisplayed(21) && !Self.IsObjectiveCompleted(21)
            Self.SetObjectiveCompleted(21, true)
        endif
        if !Self.IsObjectiveDisplayed(30)
            Self.SetObjectiveDisplayed(30, true, false)
            Self.SetActive(true)
        endif
    elseif auiStage >= 40
        if Self.GetStage() < 40
            Self.SetStage(40)
        endif
        Actor jac40 = Game.GetFormFromFile(0x00002110, "Vault13Chronicles.esp") as Actor
        Scene act1RetScStg = Game.GetFormFromFile(0x00004101, "Vault13Chronicles.esp") as Scene
        if act1RetScStg != None && act1RetScStg.IsPlaying() && !Utility.IsInMenuMode() && (jac40 == None || (!jac40.IsTalking() && !jac40.IsInDialogueWithPlayer()))
            act1RetScStg.Stop()
        endif
        hydroCoreAnalyzedInTerm = true
        SetOverseerTelemetryState(2)
        ForceQuestAlias(9, 0x00002110)
        Actor p40 = Game.GetPlayer()
        Form hLog40 = Game.GetFormFromFile(0x00001110, "Vault13Chronicles.esp")
        if p40 != None && hLog40 != None && p40.GetItemCount(hLog40) > 0
            p40.RemoveItem(hLog40, p40.GetItemCount(hLog40), true, None)
        endif
        ObjectReference relicDisplay1 = Game.GetFormFromFile(0x00002031, "Vault13Chronicles.esp") as ObjectReference
        if relicDisplay1 != None && relicDisplay1.IsDisabled()
            relicDisplay1.Enable(false)
        endif
        GiveAct1CompletionRewards()
        int[] act1ObjIds = new int[7]
        act1ObjIds[0] = 15
        act1ObjIds[1] = 16
        act1ObjIds[2] = 20
        act1ObjIds[3] = 21
        act1ObjIds[4] = 30
        act1ObjIds[5] = 35
        act1ObjIds[6] = 38
        int oIdx = 0
        while oIdx < 7
            int oid = act1ObjIds[oIdx]
            if !Self.IsObjectiveCompleted(oid)
                Self.SetObjectiveCompleted(oid, true)
            endif
            if Self.IsObjectiveDisplayed(oid)
                Self.SetObjectiveDisplayed(oid, false, false)
            endif
            oIdx += 1
        endwhile
        if !Self.IsCompleted()
            Self.CompleteAllObjectives()
            Self.CompleteQuest()
        endif
        Quest act2Quest40 = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as Quest
        if act2Quest40 != None
            if !act2Quest40.IsCompleted() && !act2Quest40.IsStageDone(40)
                if !act2Quest40.IsRunning()
                    act2Quest40.Start()
                endif
                if act2Quest40.GetStage() < 15
                    act2Quest40.SetStage(15)
                endif
            endif
        endif
        V13Act2QuestScript act2S = act2Quest40 as V13Act2QuestScript
        if act2S != None
            act2S.WakeUpAct2()
        endif
        if auiStage >= 45
            Quest act2Quest = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as Quest
            if act2Quest != None && !act2Quest.IsCompleted() && !act2Quest.IsStageDone(40)
                if !act2Quest.IsRunning()
                    act2Quest.Start()
                endif
                if act2Quest.GetStage() < 20
                    act2Quest.SetStage(20)
                endif
            endif
        endif
    endif
    lastAppliedAct1Stage = auiStage
    lastAppliedPortalClicked = portalMenuClicked
    bApplyingAct1Stage = false
EndFunction

Function CheckProgressionAndLevelGate()
    Actor player = Game.GetPlayer()
    if player == None
        return
    endif

    int curStage = Self.GetStage()
    if Self.IsCompleted() || Self.IsStageDone(40) || hydroCoreAnalyzedInTerm || rewardsGiven
        curStage = 40
    endif

    if curStage < 15
        if player.GetLevel() >= 1
            if Utility.IsInMenuMode()
                return
            endif
            if !Self.IsRunning()
                Self.Start()
            endif
            Self.SetStage(15)
            ApplyV13Act1Stage(15)
        endif
        return
    endif

    if curStage >= 15 && !introShown && !introCheckBusy
        introCheckBusy = true
        if !Utility.IsInMenuMode()
            introShown = true
            Message radioMsg = Game.GetFormFromFile(0x00001150, "Vault13Chronicles.esp") as Message
            if radioMsg != None
                radioMsg.Show(0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
            endif
        endif
        introCheckBusy = false
    endif

    if curStage >= 20 && curStage < 30
        Form hydroLog = Game.GetFormFromFile(0x00001110, "Vault13Chronicles.esp")
        if hydroLog != None && player.GetItemCount(hydroLog) > 0
            Self.SetStage(30)
            ApplyV13Act1Stage(30)
            return
        endif
    endif

    UpdateHydroCoreSequence()
    EnsureExplorerEdCorpseDead()

    if IsJacorenInDialogueOrScene()
        return
    endif

    if !bunkerVisited
        Cell mnemoCell = Game.GetFormFromFile(0x00002000, "Vault13Chronicles.esp") as Cell
        Cell v13Cell = Game.GetFormFromFile(0x00002100, "Vault13Chronicles.esp") as Cell
        Cell pCell = player.GetParentCell()
        if (mnemoCell != None && pCell == mnemoCell) || (v13Cell != None && pCell == v13Cell)
            bunkerVisited = true
            EnableMnemosyneAndVault13()
        endif
    endif
    ObjectReference extDoorCheck = Game.GetFormFromFile(0x00003005, "Vault13Chronicles.esp") as ObjectReference
    bool extDoorMisplaced = (extDoorCheck != None && (extDoorCheck.IsDisabled() || extDoorCheck.GetPositionX() < -96810.0 || extDoorCheck.GetPositionX() > -96770.0 || extDoorCheck.GetPositionY() < 94020.0 || extDoorCheck.GetPositionY() > 94070.0))
    if !v13CorridorPopulated || !exteriorInitialized || extDoorMisplaced
        v13CorridorPopulated = true
        EnableMnemosyneAndVault13()
    endif

    PurgeIntrudersFromVault13()
    UpdateVault15RouteAndCombat()
    UpdateHydroCoreSequence()
    UpdateSouthernCaliforniaMapMarkers()
    SyncWorldMap2161()

    Quest qTardisSweep = Game.GetFormFromFile(0x00015000, "Vault13Chronicles.esp") as Quest
    V13SideQuestTardisScript sTardisSweep = qTardisSweep as V13SideQuestTardisScript
    if sTardisSweep != None
        sTardisSweep.TickMotionSensorFromMainLoop()
    endif

    WorldSpace v13W = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    Cell v15C = Game.GetFormFromFile(0x00002500, "Vault13Chronicles.esp") as Cell
    bool inExtOrV15 = ((v13W != None && player.GetWorldSpace() == v13W) || (v15C != None && player.GetParentCell() == v15C))

    if ((curStage == 15 || curStage == 16) && !portalMenuClicked && !Self.IsObjectiveDisplayed(15)) || ((curStage == 15 || curStage == 16) && portalMenuClicked && !Self.IsObjectiveDisplayed(16)) || ((curStage >= 20 && curStage < 30) && ((!inExtOrV15 && !Self.IsObjectiveDisplayed(20) && !Self.IsObjectiveCompleted(20)) || (inExtOrV15 && !Self.IsObjectiveDisplayed(21)))) || (curStage == 30 && !Self.IsObjectiveDisplayed(30)) || (curStage == 35 && !Self.IsObjectiveDisplayed(35)) || (curStage == 38 && !Self.IsObjectiveDisplayed(38)) || (curStage >= 40 && (!rewardsGiven || !Self.IsCompleted()))
        ApplyV13Act1Stage(curStage)
    endif
EndFunction

Function ProcessColt6520Hit(Actor akTarget, Actor akCaster)
    if akTarget == None || akCaster == None
        return
    endif

    EffectShader shockFX = Game.GetFormFromFile(0x0006F122, "Fallout4.esm") as EffectShader
    if shockFX != None
        shockFX.Play(akTarget, 1.5)
    endif

    Actor player = Game.GetPlayer()
    if akCaster == player
        hitCounter += 1
        if hitCounter >= 3 || akTarget.IsDead()
            hitCounter = 0
            ActorValue apAV = Game.GetFormFromFile(0x000002D5, "Fallout4.esm") as ActorValue
            if apAV != None
                player.RestoreValue(apAV, 25.0)
            endif
            EffectShader constFX = Game.GetFormFromFile(0x002494E4, "Fallout4.esm") as EffectShader
            if constFX != None
                constFX.Play(player, 1.0)
            endif
            Debug.Notification("[Colt 6520 - 2161] ¡Ráfaga de 10 mm sobrecargada! (+25 PA)")
        endif
    endif
EndFunction

Event OnInit()
    RegisterPlayerEvents()
    BindRadioQuestActive()
    EnsureExplorerEdCorpseDead()
    californiaCoordsSyncedOnce = false
    if IsPlayerInAny2161Cell()
        StartTimer(1.8, 7)
    elseif IsPlayerInMnemosyneCell()
        StartTimer(0.4, 7)
    endif
    StartTimer(2.0, 1)
EndEvent

Event Actor.OnPlayerLoadGame(Actor akSender)
    RegisterPlayerEvents()
    UnstickOrphanedJacorenScenes()
    BindRadioQuestActive()
    EnsureExplorerEdCorpseDead()
    bMenuReturnBusy = false
    bGarlMenuBusy = false
    bApplyingAct1Stage = false
    bAnalyzingHydroCore = false
    introCheckBusy = false
    residentTimerActive = false
    lastSpokenResidentIdx = -1
    longMonologueResidentIdx = -1
    playerStoppedTicks = 0
    isPlayingLongMonologue = false
    isPlayingShortHelo = false
    pendingActivateResidentIdx = -1
    silencedResidentIdx = -1
    californiaCoordsSyncedOnce = false
    EnsurePlayerAndTeamAboveCaliforniaTerrain()
    RefreshV11VisitedFurniture()
    int stg = Self.GetStage()
    if Self.IsCompleted() || Self.IsStageDone(40) || hydroCoreAnalyzedInTerm || rewardsGiven
        stg = 40
    endif
    if !IsJacorenInDialogueOrScene()
        DeduplicateV13Items()
        ForceAllAct1Aliases()
        if IsPlayerInAny2161Cell()
            StartTimer(1.8, 7)
        elseif IsPlayerInMnemosyneCell()
            StartTimer(0.4, 7)
        endif
    endif
    if (stg == 15 || stg == 16) && !portalMenuClicked
        if Self.IsObjectiveDisplayed(16)
            Self.SetObjectiveDisplayed(16, false, false)
        endif
        if Self.IsObjectiveCompleted(15)
            Self.SetObjectiveCompleted(15, false)
        endif
        if !Self.IsObjectiveDisplayed(15)
            Self.SetObjectiveDisplayed(15, true, false)
            Self.SetActive(true)
        endif
    elseif (stg == 15 || stg == 16) && portalMenuClicked
        ForceQuestAlias(8, 0x00002003)
        Self.SetObjectiveCompleted(15, true)
        if Self.IsObjectiveDisplayed(15)
            Self.SetObjectiveDisplayed(15, false, false)
        endif
        if !Self.IsObjectiveDisplayed(16)
            Self.SetObjectiveDisplayed(16, true, false)
            Self.SetActive(true)
        endif
    elseif stg >= 20 && stg < 30
        Actor pLoad = Game.GetPlayer()
        WorldSpace v13WLoad = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
        Cell v15CLoad = Game.GetFormFromFile(0x00002500, "Vault13Chronicles.esp") as Cell
        bool leftV13Load = (pLoad != None && ((v13WLoad != None && pLoad.GetWorldSpace() == v13WLoad) || (v15CLoad != None && pLoad.GetParentCell() == v15CLoad)))
        if leftV13Load
            Self.SetObjectiveCompleted(20, true)
            if !Self.IsObjectiveDisplayed(21)
                Self.SetObjectiveDisplayed(21, true, false)
                Self.SetActive(true)
            endif
        else
            if !Self.IsObjectiveDisplayed(20)
                Self.SetObjectiveDisplayed(20, true, false)
                Self.SetActive(true)
            endif
        endif
    elseif stg == 30
        Self.SetObjectiveCompleted(20, true)
        if Self.IsObjectiveDisplayed(21)
            Self.SetObjectiveCompleted(21, true)
        endif
        if !Self.IsObjectiveDisplayed(30)
            Self.SetObjectiveDisplayed(30, true, false)
            Self.SetActive(true)
        endif
    elseif stg == 35 || stg == 38
        Self.SetObjectiveCompleted(20, true)
        if Self.IsObjectiveDisplayed(21)
            Self.SetObjectiveCompleted(21, true)
        endif
        Self.SetObjectiveCompleted(30, true)
        Self.SetObjectiveCompleted(35, true)
        Self.SetObjectiveDisplayed(35, false, false)
        Self.SetStage(40)
        stg = 40
    endif
    StartTimer(1.5, 1)
    if stg >= 40 || hydroCoreAnalyzedInTerm
        Scene act1RetScLoad = Game.GetFormFromFile(0x00004101, "Vault13Chronicles.esp") as Scene
        if act1RetScLoad != None && act1RetScLoad.IsPlaying()
            act1RetScLoad.Stop()
        endif
        if !Self.IsCompleted()
            if Self.IsRunning() && Self.GetStage() < 40
                Self.SetStage(40)
            else
                Self.CompleteAllObjectives()
                Self.CompleteQuest()
            endif
        endif
        ApplyV13Act1Stage(40)
        Quest act2QLoad = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as Quest
        if act2QLoad != None
            if !act2QLoad.IsCompleted() && !act2QLoad.IsStageDone(40)
                if !act2QLoad.IsRunning()
                    act2QLoad.Start()
                endif
                if act2QLoad.GetStage() < 15
                    act2QLoad.SetStage(15)
                endif
            endif
        endif
        V13Act2QuestScript act2S = act2QLoad as V13Act2QuestScript
        if act2S != None
            act2S.WakeUpAct2()
        endif
    endif
EndEvent

Event Actor.OnItemEquipped(Actor akSender, Form akBaseObject, ObjectReference akReference)
    Form colt6520 = Game.GetFormFromFile(0x00001102, "Vault13Chronicles.esp")
    Form alienBlaster = Game.GetFormFromFile(0x0000110F, "Vault13Chronicles.esp")
    Form redRyderLE = Game.GetFormFromFile(0x00001117, "Vault13Chronicles.esp")
    if colt6520 != None && akBaseObject == colt6520
        EffectShader constFX = Game.GetFormFromFile(0x002494E4, "Fallout4.esm") as EffectShader
        if constFX != None
            constFX.Play(akSender, 0.7)
        endif
        Debug.Notification("[Colt 6520 10 mm] Pistola reglamentaria del Refugio 13 lista: Descarga cinética cada 3 impactos (+25 PA)")
    elseif alienBlaster != None && akBaseObject == alienBlaster
        EffectShader constFX2 = Game.GetFormFromFile(0x002494E4, "Fallout4.esm") as EffectShader
        if constFX2 != None
            constFX2.Play(akSender, 0.7)
        endif
        Debug.Notification("[Bláster Alienígena - Área 51] Arma extraterrestre de Fallout 1 activa: Sobrecarga de plasma cada 3 impactos (+35 PA / +25 PS)")
    elseif redRyderLE != None && akBaseObject == redRyderLE
        EffectShader constFX3 = Game.GetFormFromFile(0x002494E4, "Fallout4.esm") as EffectShader
        if constFX3 != None
            constFX3.Play(akSender, 0.7)
        endif
        Debug.Notification("[Red Ryder LE BB Gun] Carabina de edición limitada de Bob lista: Impacto crítico perforante cada 4 disparos (+25 PA / +15 PS)")
    endif
EndEvent

Function ReturnPlayerToCommonwealthFromTerminal()
    if bMenuReturnBusy
        return
    endif
    bMenuReturnBusy = true
    SyncVault13ExpeditionDoors()
    StartTimer(0.35, 5)
EndFunction

Function SetSingleMapMarkerState(int aiMarkerFid, bool abVisited, bool abShowOnMap)
    ObjectReference mk = Game.GetFormFromFile(aiMarkerFid, "Vault13Chronicles.esp") as ObjectReference
    if mk == None
        return
    endif
    if mk.IsDisabled()
        mk.Enable(false)
    endif
    if abVisited
        if !mk.CanFastTravelToMarker()
            mk.AddToMap(true)
            mk.EnableFastTravel(true)
        endif
    elseif abShowOnMap
        if !mk.IsMapMarkerVisible()
            mk.AddToMap(false)
        endif
    endif
EndFunction

float Function SmoothStepV13(float e0, float e1, float x)
    if x <= e0
        return 0.0
    elseif x >= e1
        return 1.0
    endif
    float t = (x - e0) / (e1 - e0)
    return t * t * (3.0 - 2.0 * t)
EndFunction

float Function Atan2RadV13(float dy, float dx)
    if dx > 0.0
        return Math.DegreesToRadians(Math.atan(dy / dx))
    elseif dx < 0.0
        float a = Math.DegreesToRadians(Math.atan(dy / dx))
        if dy >= 0.0
            return a + 3.14159265
        else
            return a - 3.14159265
        endif
    elseif dy > 0.0
        return 1.57079633
    elseif dy < 0.0
        return -1.57079633
    endif
    return 0.0
EndFunction

float Function EvalCoastlineXV13(float wy)
    float t = (40960.0 - wy) / 81920.0
    if t < 0.0
        t = 0.0
    elseif t > 1.0
        t = 1.0
    endif
    float rip = 650.0 * Math.sin((wy / 5200.0 + 0.6) * 57.2957795) + 320.0 * Math.cos((wy / 2700.0 - 0.3) * 57.2957795)
    return -38600.0 + 13200.0 * Math.pow(t, 1.35) + rip
EndFunction

float Function EvalSegDistV13(float wx, float wy, float[] sx0, float[] sy0, float[] sx1, float[] sy1, int count, float maxR)
    float best = maxR
    int i = 0
    while i < count
        float x0 = sx0[i]
        float y0 = sy0[i]
        float dx = sx1[i] - x0
        float dy = sy1[i] - y0
        float l2 = dx * dx + dy * dy
        if l2 < 1.0
            l2 = 1.0
        endif
        float t = ((wx - x0) * dx + (wy - y0) * dy) / l2
        if t < 0.0
            t = 0.0
        elseif t > 1.0
            t = 1.0
        endif
        float ex = wx - (x0 + t * dx)
        float ey = wy - (y0 + t * dy)
        float d = Math.sqrt(ex * ex + ey * ey)
        if d < best
            best = d
        endif
        i += 1
    endwhile
    return best
EndFunction

float Function EvalHighwayDistV13(float wx, float wy)
    float[] hx0 = new float[21]
    float[] hy0 = new float[21]
    float[] hx1 = new float[21]
    float[] hy1 = new float[21]
    hx0[0] = -18000.0
    hy0[0] = 33500.0
    hx1[0] = -7000.0
    hy1[0] = 33000.0
    hx0[1] = -7000.0
    hy0[1] = 33000.0
    hx1[1] = -500.0
    hy1[1] = 28500.0
    hx0[2] = -500.0
    hy0[2] = 28500.0
    hx1[2] = 6500.0
    hy1[2] = 23500.0
    hx0[3] = 6500.0
    hy0[3] = 23500.0
    hx1[3] = 21500.0
    hy1[3] = 18500.0
    hx0[4] = 21500.0
    hy0[4] = 18500.0
    hx1[4] = 33500.0
    hy1[4] = 13500.0
    hx0[5] = 6500.0
    hy0[5] = 23500.0
    hx1[5] = 7500.0
    hy1[5] = 5500.0
    hx0[6] = 7500.0
    hy0[6] = 5500.0
    hx1[6] = 20500.0
    hy1[6] = 5000.0
    hx0[7] = 20500.0
    hy0[7] = 5000.0
    hx1[7] = 29000.0
    hy1[7] = -2000.0
    hx0[8] = 7500.0
    hy0[8] = 5500.0
    hx1[8] = 5500.0
    hy1[8] = -4800.0
    hx0[9] = 5500.0
    hy0[9] = -4800.0
    hx1[9] = -3500.0
    hy1[9] = -13500.0
    hx0[10] = -3500.0
    hy0[10] = -13500.0
    hx1[10] = -5600.0
    hy1[10] = -32200.0
    hx0[11] = -5600.0
    hy0[11] = -32200.0
    hx1[11] = -19500.0
    hy1[11] = -31500.0
    hx0[12] = -31000.0
    hy0[12] = 31000.0
    hx1[12] = -22500.0
    hy1[12] = 1200.0
    hx0[13] = -22500.0
    hy0[13] = 1200.0
    hx1[13] = -24500.0
    hy1[13] = -7500.0
    hx0[14] = -24500.0
    hy0[14] = -7500.0
    hx1[14] = -19500.0
    hy1[14] = -31500.0
    hx0[15] = -24500.0
    hy0[15] = -7500.0
    hx1[15] = -3500.0
    hy1[15] = -13500.0
    hx0[16] = -3500.0
    hy0[16] = -13500.0
    hx1[16] = 10500.0
    hy1[16] = -15500.0
    hx0[17] = 10500.0
    hy0[17] = -15500.0
    hx1[17] = 25500.0
    hy1[17] = -11500.0
    hx0[18] = 25500.0
    hy0[18] = -11500.0
    hx1[18] = 31500.0
    hy1[18] = -31500.0
    hx0[19] = -5600.0
    hy0[19] = -32200.0
    hx1[19] = 8500.0
    hy1[19] = -28000.0
    hx0[20] = 8500.0
    hy0[20] = -28000.0
    hx1[20] = 20000.0
    hy1[20] = -33500.0
    return EvalSegDistV13(wx, wy, hx0, hy0, hx1, hy1, 21, 2400.0)
EndFunction

float Function EvalArroyoDistV13(float wx, float wy)
    float[] ax0 = new float[13]
    float[] ay0 = new float[13]
    float[] ax1 = new float[13]
    float[] ay1 = new float[13]
    ax0[0] = -3200.0
    ay0[0] = 37500.0
    ax1[0] = -1200.0
    ay1[0] = 24000.0
    ax0[1] = -1200.0
    ay0[1] = 24000.0
    ax1[1] = 1600.0
    ay1[1] = 12500.0
    ax0[2] = 1600.0
    ay0[2] = 12500.0
    ax1[2] = 2400.0
    ay1[2] = -1500.0
    ax0[3] = 2400.0
    ay0[3] = -1500.0
    ax1[3] = 4200.0
    ay1[3] = -9800.0
    ax0[4] = 18500.0
    ay0[4] = 26500.0
    ax1[4] = 14200.0
    ay1[4] = 16800.0
    ax0[5] = 14200.0
    ay0[5] = 16800.0
    ax1[5] = 13800.0
    ay1[5] = 8200.0
    ax0[6] = 13800.0
    ay0[6] = 8200.0
    ax1[6] = 17800.0
    ay1[6] = -1800.0
    ax0[7] = -15500.0
    ay0[7] = 21500.0
    ax1[7] = -19800.0
    ay1[7] = 12200.0
    ax0[8] = -19800.0
    ay0[8] = 12200.0
    ax1[8] = -27200.0
    ay1[8] = 7200.0
    ax0[9] = -27200.0
    ay0[9] = 7200.0
    ax1[9] = -34500.0
    ay1[9] = 5200.0
    ax0[10] = 9200.0
    ay0[10] = -21200.0
    ax1[10] = -4600.0
    ay1[10] = -23200.0
    ax0[11] = -4600.0
    ay0[11] = -23200.0
    ax1[11] = -16800.0
    ay1[11] = -24200.0
    ax0[12] = -16800.0
    ay0[12] = -24200.0
    ax1[12] = -32000.0
    ay1[12] = -25200.0
    return EvalSegDistV13(wx, wy, ax0, ay0, ax1, ay1, 13, 1450.0)
EndFunction

float Function EvalCaliforniaGroundZ(float wx, float wy)
    float shoreX = EvalCoastlineXV13(wy)
    if wx < shoreX
        float depthT = SmoothStepV13(0.0, 6500.0, shoreX - wx)
        float d1x = (wx + 36800.0) * 0.75
        float d1y = (wy + 15500.0) * 1.25
        float dIsl1 = Math.sqrt(d1x * d1x + d1y * d1y)
        float d2x = (wx + 32200.0) * 0.80
        float d2y = (wy + 33500.0) * 1.20
        float dIsl2 = Math.sqrt(d2x * d2x + d2y * d2y)
        float islBoost = 0.0
        if dIsl1 < 2600.0
            float v1 = 520.0 * (1.0 - SmoothStepV13(600.0, 2600.0, dIsl1))
            if v1 > islBoost
                islBoost = v1
            endif
        endif
        if dIsl2 < 2400.0
            float v2 = 480.0 * (1.0 - SmoothStepV13(550.0, 2400.0, dIsl2))
            if v2 > islBoost
                islBoost = v2
            endif
        endif
        return -520.0 * depthT + islBoost
    endif
    float[] pX = new float[56]
    float[] pY = new float[56]
    float[] pZ = new float[56]
    float[] pRf = new float[56]
    float[] pRb = new float[56]
    pX[0] = -31000.0
    pY[0] = 31000.0
    pZ[0] = 280.0
    pRf[0] = 2600.0
    pRb[0] = 4600.0
    pX[1] = -31500.0
    pY[1] = 16500.0
    pZ[1] = 160.0
    pRf[1] = 1200.0
    pRb[1] = 2400.0
    pX[2] = -20000.0
    pY[2] = 19500.0
    pZ[2] = 160.0
    pRf[2] = 1400.0
    pRb[2] = 2600.0
    pX[3] = -18000.0
    pY[3] = 33500.0
    pZ[3] = 320.0
    pRf[3] = 1500.0
    pRb[3] = 2800.0
    pX[4] = -7000.0
    pY[4] = 33000.0
    pZ[4] = 320.0
    pRf[4] = 2200.0
    pRb[4] = 4200.0
    pX[5] = 6500.0
    pY[5] = 23500.0
    pZ[5] = 160.0
    pRf[5] = 3800.0
    pRb[5] = 5800.0
    pX[6] = 16000.0
    pY[6] = 34500.0
    pZ[6] = 160.0
    pRf[6] = 1600.0
    pRb[6] = 3000.0
    pX[7] = 26500.0
    pY[7] = 33500.0
    pZ[7] = 200.0
    pRf[7] = 2000.0
    pRb[7] = 3600.0
    pX[8] = 35000.0
    pY[8] = 24500.0
    pZ[8] = 200.0
    pRf[8] = 1800.0
    pRb[8] = 3200.0
    pX[9] = 21500.0
    pY[9] = 18500.0
    pZ[9] = 200.0
    pRf[9] = 1400.0
    pRb[9] = 2600.0
    pX[10] = 33500.0
    pY[10] = 13500.0
    pZ[10] = 240.0
    pRf[10] = 2000.0
    pRb[10] = 3600.0
    pX[11] = 7500.0
    pY[11] = 5500.0
    pZ[11] = 80.0
    pRf[11] = 3600.0
    pRb[11] = 5600.0
    pX[12] = 20500.0
    pY[12] = 5000.0
    pZ[12] = 80.0
    pRf[12] = 1500.0
    pRb[12] = 2800.0
    pX[13] = 5500.0
    pY[13] = -4800.0
    pZ[13] = 80.0
    pRf[13] = 1200.0
    pRb[13] = 2400.0
    pX[14] = -4000.0
    pY[14] = 2000.0
    pZ[14] = 80.0
    pRf[14] = 2200.0
    pRb[14] = 3800.0
    pX[15] = -5500.0
    pY[15] = 13000.0
    pZ[15] = 80.0
    pRf[15] = 1500.0
    pRb[15] = 2800.0
    pX[16] = -18500.0
    pY[16] = 6500.0
    pZ[16] = 80.0
    pRf[16] = 1600.0
    pRb[16] = 3000.0
    pX[17] = -24500.0
    pY[17] = -7500.0
    pZ[17] = 120.0
    pRf[17] = 2600.0
    pRb[17] = 4600.0
    pX[18] = -3500.0
    pY[18] = -13500.0
    pZ[18] = 80.0
    pRf[18] = 3800.0
    pRb[18] = 5800.0
    pX[19] = -15000.0
    pY[19] = -18500.0
    pZ[19] = 96.0
    pRf[19] = 1600.0
    pRb[19] = 3000.0
    pX[20] = 10500.0
    pY[20] = -15500.0
    pZ[20] = 48.0
    pRf[20] = 1400.0
    pRb[20] = 2600.0
    pX[21] = -19500.0
    pY[21] = -31500.0
    pZ[21] = 40.0
    pRf[21] = 3200.0
    pRb[21] = 5200.0
    pX[22] = -5600.0
    pY[22] = -32200.0
    pZ[22] = 40.0
    pRf[22] = 3600.0
    pRb[22] = 5600.0
    pX[23] = 8500.0
    pY[23] = -28000.0
    pZ[23] = 40.0
    pRf[23] = 2200.0
    pRb[23] = 3800.0
    pX[24] = 20000.0
    pY[24] = -33500.0
    pZ[24] = 160.0
    pRf[24] = 1600.0
    pRb[24] = 3000.0
    pX[25] = 31500.0
    pY[25] = -31500.0
    pZ[25] = 120.0
    pRf[25] = 2600.0
    pRb[25] = 4800.0
    pX[26] = -500.0
    pY[26] = 28500.0
    pZ[26] = 240.0
    pRf[26] = 1200.0
    pRb[26] = 2400.0
    pX[27] = 14000.0
    pY[27] = 5200.0
    pZ[27] = 80.0
    pRf[27] = 1200.0
    pRb[27] = 2400.0
    pX[28] = -22500.0
    pY[28] = 1200.0
    pZ[28] = 120.0
    pRf[28] = 1200.0
    pRb[28] = 2400.0
    pX[29] = 2800.0
    pY[29] = -13500.0
    pZ[29] = 80.0
    pRf[29] = 1400.0
    pRb[29] = 2600.0
    pX[30] = 1800.0
    pY[30] = -29800.0
    pZ[30] = 40.0
    pRf[30] = 1500.0
    pRb[30] = 2800.0
    pX[31] = -26500.0
    pY[31] = 23500.0
    pZ[31] = 240.0
    pRf[31] = 1200.0
    pRb[31] = 2200.0
    pX[32] = -14500.0
    pY[32] = 25500.0
    pZ[32] = 440.0
    pRf[32] = 1200.0
    pRb[32] = 2200.0
    pX[33] = 12500.0
    pY[33] = 28500.0
    pZ[33] = 200.0
    pRf[33] = 1200.0
    pRb[33] = 2200.0
    pX[34] = 28500.0
    pY[34] = 27500.0
    pZ[34] = 256.0
    pRf[34] = 1200.0
    pRb[34] = 2200.0
    pX[35] = -11500.0
    pY[35] = 18500.0
    pZ[35] = 392.0
    pRf[35] = 1200.0
    pRb[35] = 2200.0
    pX[36] = 15500.0
    pY[36] = 12500.0
    pZ[36] = 136.0
    pRf[36] = 1200.0
    pRb[36] = 2200.0
    pX[37] = -27500.0
    pY[37] = 10500.0
    pZ[37] = 272.0
    pRf[37] = 1200.0
    pRb[37] = 2200.0
    pX[38] = -12500.0
    pY[38] = -500.0
    pZ[38] = 128.0
    pRf[38] = 1200.0
    pRb[38] = 2200.0
    pX[39] = 13500.0
    pY[39] = -4500.0
    pZ[39] = 88.0
    pRf[39] = 1200.0
    pRb[39] = 2200.0
    pX[40] = 20500.0
    pY[40] = -6500.0
    pZ[40] = 72.0
    pRf[40] = 1200.0
    pRb[40] = 2200.0
    pX[41] = -24500.0
    pY[41] = -19500.0
    pZ[41] = 144.0
    pRf[41] = 1200.0
    pRb[41] = 2200.0
    pX[42] = -11500.0
    pY[42] = -26500.0
    pZ[42] = 208.0
    pRf[42] = 1200.0
    pRb[42] = 2200.0
    pX[43] = 3500.0
    pY[43] = -21500.0
    pZ[43] = 200.0
    pRf[43] = 1200.0
    pRb[43] = 2200.0
    pX[44] = 17500.0
    pY[44] = -21500.0
    pZ[44] = 96.0
    pRf[44] = 1200.0
    pRb[44] = 2200.0
    pX[45] = 29500.0
    pY[45] = -20500.0
    pZ[45] = 96.0
    pRf[45] = 1200.0
    pRb[45] = 2200.0
    pX[46] = 14500.0
    pY[46] = -33500.0
    pZ[46] = 96.0
    pRf[46] = 1200.0
    pRb[46] = 2200.0
    pX[47] = 31500.0
    pY[47] = -33000.0
    pZ[47] = 120.0
    pRf[47] = 1650.0
    pRb[47] = 2650.0
    pX[48] = -5460.0
    pY[48] = 12880.0
    pZ[48] = 80.0
    pRf[48] = 2050.0
    pRb[48] = 3050.0
    pX[49] = 28520.0
    pY[49] = 4580.0
    pZ[49] = 112.0
    pRf[49] = 420.0
    pRb[49] = 1200.0
    pX[50] = -11460.0
    pY[50] = -23480.0
    pZ[50] = 144.0
    pRf[50] = 420.0
    pRb[50] = 1200.0
    pX[51] = -24460.0
    pY[51] = 10540.0
    pZ[51] = 184.0
    pRf[51] = 380.0
    pRb[51] = 1100.0
    pX[52] = -26220.0
    pY[52] = 12260.0
    pZ[52] = 176.0
    pRf[52] = 420.0
    pRb[52] = 1150.0
    pX[53] = -11560.0
    pY[53] = -5500.0
    pZ[53] = 112.0
    pRf[53] = 380.0
    pRb[53] = 1100.0
    pX[54] = -13300.0
    pY[54] = -3800.0
    pZ[54] = 136.0
    pRf[54] = 320.0
    pRb[54] = 960.0
    pX[55] = -30760.0
    pY[55] = 2500.0
    pZ[55] = 96.0
    pRf[55] = 420.0
    pRb[55] = 1100.0
    float coastalRise = SmoothStepV13(0.0, 2200.0, wx - shoreX)
    float wSum = 0.0
    float zSum = 0.0
    float mtnClear = 1.0
    float duneClear = 1.0
    int i = 0
    while i < 56
        float dxp = wx - pX[i]
        float dyp = wy - pY[i]
        float d2 = dxp * dxp + dyp * dyp
        float wIdw = 1.0 / (d2 + 17640000.0)
        wSum += wIdw
        zSum += pZ[i] * wIdw
        float rm1 = pRb[i] + 2400.0
        if d2 < rm1 * rm1
            float d = Math.sqrt(d2)
            float cm = SmoothStepV13(pRf[i] + 350.0, rm1, d)
            if cm < mtnClear
                mtnClear = cm
            endif
            float rd1 = pRb[i] + 850.0
            if d < rd1
                float cd = SmoothStepV13(pRf[i] + 120.0, rd1, d)
                if cd < duneClear
                    duneClear = cd
                endif
            endif
        endif
        i += 1
    endwhile
    float dxNec = 0.0
    if wx < 23000.0
        dxNec = 23000.0 - wx
    elseif wx > 36000.0
        dxNec = wx - 36000.0
    endif
    float dyNec = 0.0
    if wy < -14000.0
        dyNec = -14000.0 - wy
    elseif wy > 500.0
        dyNec = wy - 500.0
    endif
    float dNec = Math.sqrt(dxNec * dxNec + dyNec * dyNec)
    if dNec < 3800.0
        float cmNec = SmoothStepV13(300.0, 3800.0, dNec)
        if cmNec < mtnClear
            mtnClear = cmNec
        endif
        float cdNec = SmoothStepV13(200.0, 3000.0, dNec)
        if cdNec < duneClear
            duneClear = cdNec
        endif
    endif
    float dxBon = 0.0
    if wx < -9800.0
        dxBon = -9800.0 - wx
    elseif wx > 3900.0
        dxBon = wx - 3900.0
    endif
    float dyBon = 0.0
    if wy < -37000.0
        dyBon = -37000.0 - wy
    elseif wy > -29000.0
        dyBon = wy + 29000.0
    endif
    float dBon = Math.sqrt(dxBon * dxBon + dyBon * dyBon)
    if dBon < 3600.0
        float cmBon = SmoothStepV13(300.0, 3600.0, dBon)
        if cmBon < mtnClear
            mtnClear = cmBon
        endif
        float cdBon = SmoothStepV13(200.0, 2800.0, dBon)
        if cdBon < duneClear
            duneClear = cdBon
        endif
    endif
    float dxNc = wx - 29500.0
    float dyNc = wy + 6750.0
    wSum += 2.0 / (dxNc * dxNc + dyNc * dyNc + 30250000.0)
    float regZ = 100.0
    if wSum > 0.0
        regZ = zSum / wSum
    endif
    float ux = wx + 2600.0 * Math.sin((wy * 0.00017 + 0.7) * 57.2957795) + 1350.0 * Math.cos((wx * 0.00013 - wy * 0.00021) * 57.2957795)
    float uy = wy + 2500.0 * Math.cos((wx * 0.00016 - 0.4) * 57.2957795) + 1250.0 * Math.sin((wx * 0.00023 + wy * 0.00014) * 57.2957795)
    float rn1 = 1.0 - Math.abs(0.55 * Math.sin((ux * 0.00028 + uy * 0.00011) * 57.2957795) + 0.45 * Math.cos((ux * 0.00014 - uy * 0.00031) * 57.2957795))
    float rn2 = 1.0 - Math.abs(0.52 * Math.sin((ux * 0.00057 - uy * 0.00038 + 1.1) * 57.2957795) + 0.48 * Math.cos((ux * 0.00043 + uy * 0.00061) * 57.2957795))
    float ridgeF = 0.65 * (rn1 * rn1) + 0.35 * (rn2 * rn2)
    float d1 = Math.sin((ux * 0.00019 + uy * 0.00015) * 57.2957795)
    float d2 = Math.cos((ux * 0.00039 - uy * 0.00033 + 0.6 * d1) * 57.2957795)
    float dunes = (82.0 * d1 + 54.0 * d2) * duneClear
    float northSierra = 0.0
    if uy > 27500.0
        northSierra = SmoothStepV13(27500.0, 39800.0, uy) * (680.0 + 1480.0 * ridgeF)
    endif
    float spineAxisX = -9800.0 + 2800.0 * Math.sin((wy * 0.00011) * 57.2957795)
    float spineDx = Math.abs(ux - spineAxisX)
    float sierraSpine = 0.0
    if spineDx < 7600.0 && wy > -9000.0
        float sb = 1.0 - spineDx / 7600.0
        float slat = SmoothStepV13(-9000.0, 3500.0, wy) * (1.0 - 0.35 * SmoothStepV13(27000.0, 35000.0, wy))
        sierraSpine = (sb * sb) * slat * (440.0 + 880.0 * ridgeF)
    endif
    float neMojave = 0.0
    if wx > 12500.0 && wy > 7500.0
        float neMask = SmoothStepV13(12500.0, 38000.0, ux) * SmoothStepV13(7500.0, 36500.0, uy)
        float mesaRaw = 0.5 + 0.5 * Math.sin((ux * 0.00023 - uy * 0.00019 + 0.7 * rn1) * 57.2957795)
        float ms = mesaRaw * 3.0
        int mf = Math.Floor(ms)
        float mesaStep = ((mf as float) + SmoothStepV13(0.30, 0.85, ms - (mf as float))) / 3.0
        neMojave = neMask * (340.0 + 1160.0 * mesaStep)
    endif
    float eastRim = 0.0
    if ux > 31000.0
        eastRim = SmoothStepV13(31000.0, 40200.0, ux) * (380.0 + 680.0 * ridgeF)
    endif
    float coastDist = wx - shoreX
    float coastBluff = SmoothStepV13(400.0, 2600.0, coastDist) * (1.0 - SmoothStepV13(3800.0, 8200.0, coastDist)) * (160.0 + 100.0 * rn1)
    float coastRange = 0.0
    if coastDist > 3000.0 && coastDist < 18000.0 && wy > -26500.0
        float crb = SmoothStepV13(3000.0, 7800.0, coastDist) * (1.0 - SmoothStepV13(10500.0, 18000.0, coastDist))
        float crl = SmoothStepV13(-26500.0, -14000.0, wy) * (1.0 - 0.45 * SmoothStepV13(24000.0, 33000.0, wy))
        coastRange = crb * crl * (320.0 + 620.0 * ridgeF)
    endif
    float transAxisY = -22200.0 + 1900.0 * Math.sin((wx * 0.00013) * 57.2957795)
    float transDy = Math.abs(uy - transAxisY)
    float transRange = 0.0
    if transDy < 6200.0 && wx > -23000.0 && wx < 27500.0
        float tb = 1.0 - transDy / 6200.0
        float tlon = SmoothStepV13(-23000.0, -12000.0, wx) * (1.0 - SmoothStepV13(18000.0, 27500.0, wx))
        transRange = (tb * tb) * tlon * (420.0 + 820.0 * ridgeF)
    endif
    float gx = ux - 31500.0
    float gy = uy + 31500.0
    float glowDist = Math.sqrt(gx * gx + gy * gy)
    float gval = 1.0 - Math.abs(glowDist - 7000.0) / 2200.0
    float glowRing = 0.0
    if gval > 0.0
        glowRing = gval * 380.0
    endif
    float southRim = 0.0
    if wy < -37600.0 && coastDist > 1200.0
        southRim = (1.0 - SmoothStepV13(-43500.0, -37600.0, wy)) * SmoothStepV13(1200.0, 5200.0, coastDist) * (420.0 + 560.0 * ridgeF)
    endif
    float mtnRelief = northSierra + sierraSpine + neMojave + eastRim + coastBluff + coastRange + transRange + glowRing + southRim
    float dHwy = EvalHighwayDistV13(wx, wy)
    float roadCrown = 0.0
    if dHwy < 2400.0
        mtnRelief *= (0.24 + 0.76 * SmoothStepV13(420.0, 2400.0, dHwy))
        roadCrown = (1.0 - SmoothStepV13(180.0, 520.0, dHwy)) * 20.0
    endif
    float wig = 380.0 * Math.sin((wx * 0.00041 + wy * 0.00047) * 57.2957795) + 180.0 * Math.cos((wx * 0.00083 - wy * 0.00079) * 57.2957795)
    float dArr = EvalArroyoDistV13(wx + wig, wy - wig * 0.75)
    float arroyoCut = 0.0
    if dArr < 1450.0
        arroyoCut = 180.0 * (1.0 - SmoothStepV13(220.0, 1450.0, dArr))
    endif
    float zRaw = regZ + dunes + mtnRelief * mtnClear + roadCrown * duneClear
    if arroyoCut > 0.0
        zRaw -= arroyoCut * duneClear
        if zRaw < 20.0
            zRaw = 20.0
        endif
    endif
    float z = zRaw * coastalRise
    if dNec < 3400.0
        z *= SmoothStepV13(0.0, 3400.0, dNec)
    endif
    if dBon < 2600.0
        z = 40.0 + (z - 40.0) * SmoothStepV13(0.0, 2600.0, dBon)
    endif
    float shoreBlend = SmoothStepV13(0.0, 400.0, wx - shoreX)
    bool hasLock = false
    float lockedPz = 0.0
    float bwSum = 0.0
    float bpzSum = 0.0
    float maxInf = 0.0
    i = 0
    while i < 56
        float dxp2 = wx - pX[i]
        float dyp2 = wy - pY[i]
        float rmax = pRb[i] + 1500.0
        if Math.Abs(dxp2) < rmax && Math.Abs(dyp2) < rmax
            float d2b = Math.sqrt(dxp2 * dxp2 + dyp2 * dyp2)
            if d2b <= pRf[i]
                lockedPz = pZ[i] * shoreBlend
                hasLock = true
                i = 56
            else
                float ang = Atan2RadV13(dyp2, dxp2)
                float rBEff = pRb[i] + 650.0 + 420.0 * Math.sin((3.0 * ang + pX[i] * 0.0007) * 57.2957795) + 280.0 * Math.cos((5.0 * ang - pY[i] * 0.0009) * 57.2957795)
                if d2b < rBEff
                    float tRim = (d2b - pRf[i]) / (rBEff - pRf[i])
                    float inf = 1.0 - SmoothStepV13(0.0, 1.0, tRim)
                    if inf > maxInf
                        maxInf = inf
                    endif
                    float wP = (inf * inf) / (tRim * tRim + 0.000001)
                    bwSum += wP
                    bpzSum += (pZ[i] * shoreBlend) * wP
                endif
            endif
        endif
        i += 1
    endwhile
    if hasLock
        z = lockedPz
    elseif maxInf > 0.0 && bwSum > 0.0
        z = (bpzSum / bwSum) * maxInf + z * (1.0 - maxInf)
    endif
    if dNec == 0.0
        z = 0.0
    endif
    if dBon == 0.0
        z = 40.0
    endif
    return z
EndFunction

Function EnsureActorSafeCaliforniaCoordsV13(Actor akActor, WorldSpace akWorld)
    if akActor == None || akWorld == None || akActor.IsDead() || akActor.IsDisabled() || !akActor.Is3DLoaded()
        return
    endif
    if akActor.GetWorldSpace() != akWorld
        return
    endif
    float ax = akActor.GetPositionX()
    float ay = akActor.GetPositionY()
    float az = akActor.GetPositionZ()
    bool outBounds = false
    if ax < -39100.0
        ax = -38600.0
        outBounds = true
    elseif ax > 39100.0
        ax = 38600.0
        outBounds = true
    endif
    if ay < -39100.0
        ay = -38600.0
        outBounds = true
    elseif ay > 39100.0
        ay = 38600.0
        outBounds = true
    endif
    float groundZ = EvalCaliforniaGroundZ(ax, ay)
    if outBounds
        float clampZ = az
        if clampZ < groundZ + 12.0
            clampZ = groundZ + 12.0
        endif
        akActor.SetPosition(ax, ay, clampZ)
    elseif az >= -20.0 && az < (groundZ - 72.0)
        akActor.SetPosition(ax, ay, groundZ + 12.0)
    endif
EndFunction

Function EnsurePlayerAndTeamAboveCaliforniaTerrain()
    WorldSpace v13World = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    Actor player = Game.GetPlayer()
    if player == None || v13World == None || player.GetWorldSpace() != v13World
        return
    endif
    EnsureActorSafeCaliforniaCoordsV13(player, v13World)
    int[] compFids = new int[5]
    compFids[0] = 0x000035B3
    compFids[1] = 0x000035A4
    compFids[2] = 0x000035C2
    compFids[3] = 0x00003620
    compFids[4] = 0x000035A1
    int cIdx = 0
    while cIdx < 5
        Actor compAct = Game.GetFormFromFile(compFids[cIdx], "Vault13Chronicles.esp") as Actor
        if compAct != None
            EnsureActorSafeCaliforniaCoordsV13(compAct, v13World)
        endif
        cIdx += 1
    endwhile
EndFunction

Function SyncAllCaliforniaPersistentCoords()
    if !IsPlayerInAny2161Cell()
        return
    endif
    californiaCoordsSyncedOnce = true
    Actor player = Game.GetPlayer()
    WorldSpace v13World = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    bool playerInExt = (player != None && v13World != None && player.GetWorldSpace() == v13World)

    ObjectReference sync3405 = Game.GetFormFromFile(0x00003405, "Vault13Chronicles.esp") as ObjectReference
    if sync3405 != None
        if Math.Abs(sync3405.GetPositionX() - (-7000.0)) > 10.0 || Math.Abs(sync3405.GetPositionY() - 33000.0) > 10.0
            sync3405.SetPosition(-7000.0, 33000.0, 320.0)
            sync3405.SetAngle(0.0, 0.0, 180.0)
        endif
    endif

    ; 1. Synchronize all 31 Fast-Travel Arrival Markers (0x00003510..0x0000352E) in the 20x20 (400-cell) worldspace
    float[] ftX = new float[31]
    float[] ftY = new float[31]
    float[] ftZ = new float[31]
    ftX[0] = -7000.0
    ftY[0] = 33000.0
    ftZ[0] = 320.0
    ftX[1] = -7000.0
    ftY[1] = 33000.0
    ftZ[1] = 320.0
    ftX[2] = 6500.0
    ftY[2] = 23320.0
    ftZ[2] = 160.0
    ftX[3] = 33500.0
    ftY[3] = 13440.0
    ftZ[3] = 240.0
    ftX[4] = 28000.0
    ftY[4] = -8120.0
    ftZ[4] = 0.0
    ftX[5] = 33500.0
    ftY[5] = -7120.0
    ftZ[5] = 0.0
    ftX[6] = 25500.0
    ftY[6] = -11620.0
    ftZ[6] = 0.0
    ftX[7] = 29000.0
    ftY[7] = -2120.0
    ftZ[7] = 0.0
    ftX[8] = -24500.0
    ftY[8] = -7680.0
    ftZ[8] = 120.0
    ftX[9] = -31000.0
    ftY[9] = 30820.0
    ftZ[9] = 280.0
    ftX[10] = -19500.0
    ftY[10] = -31860.0
    ftZ[10] = 40.0
    ftX[11] = -18000.0
    ftY[11] = 33360.0
    ftZ[11] = 320.0
    ftX[12] = 7500.0
    ftY[12] = 5500.0
    ftZ[12] = 80.0
    ftX[13] = -3500.0
    ftY[13] = -13460.0
    ftZ[13] = 80.0
    ftX[14] = 21500.0
    ftY[14] = 18320.0
    ftZ[14] = 200.0
    ftX[15] = 31500.0
    ftY[15] = -33850.0
    ftZ[15] = 120.0
    ftX[16] = -5600.0
    ftY[16] = -32280.0
    ftZ[16] = 40.0
    ftX[17] = 16000.0
    ftY[17] = 34140.0
    ftZ[17] = 160.0
    ftX[18] = 26500.0
    ftY[18] = 33140.0
    ftZ[18] = 200.0
    ftX[19] = 35000.0
    ftY[19] = 24140.0
    ftZ[19] = 200.0
    ftX[20] = -18500.0
    ftY[20] = 6140.0
    ftZ[20] = 80.0
    ftX[21] = -5460.0
    ftY[21] = 12640.0
    ftZ[21] = 80.0
    ftX[22] = -4000.0
    ftY[22] = 1680.0
    ftZ[22] = 80.0
    ftX[23] = -15000.0
    ftY[23] = -19100.0
    ftZ[23] = 102.0
    ftX[24] = -31840.0
    ftY[24] = 16180.0
    ftZ[24] = 160.0
    ftX[25] = 10160.0
    ftY[25] = -15820.0
    ftZ[25] = 48.0
    ftX[26] = -20380.0
    ftY[26] = 19160.0
    ftZ[26] = 160.0
    ftX[27] = 19440.0
    ftY[27] = -34040.0
    ftZ[27] = 160.0
    ftX[28] = 20180.0
    ftY[28] = 4760.0
    ftZ[28] = 80.0
    ftX[29] = 5260.0
    ftY[29] = -4980.0
    ftZ[29] = 80.0
    ftX[30] = 8500.0
    ftY[30] = -28320.0
    ftZ[30] = 40.0

    int fIdx = 0
    while fIdx < 31
        ObjectReference ftRef = Game.GetFormFromFile(0x00003510 + fIdx, "Vault13Chronicles.esp") as ObjectReference
        if ftRef != None
            if ftRef.IsDisabled()
                ftRef.Enable(false)
            endif
            if Math.Abs(ftRef.GetPositionX() - ftX[fIdx]) > 10.0 || Math.Abs(ftRef.GetPositionY() - ftY[fIdx]) > 10.0 || Math.Abs(ftRef.GetPositionZ() - ftZ[fIdx]) > 10.0
                ftRef.SetPosition(ftX[fIdx], ftY[fIdx], ftZ[fIdx])
            endif
        endif
        fIdx += 1
    endwhile

    ; 2. Synchronize all 11 Surface Load Doors (0x00003500..0x0000350A) to their 3D monument/bunker portals
    float[] sdX = new float[11]
    float[] sdY = new float[11]
    float[] sdZ = new float[11]
    int[] sdFtFid = new int[11]
    sdX[0] = -18000.0
    sdY[0] = 33500.0
    sdZ[0] = 320.0
    sdFtFid[0] = 0x0000351B
    sdX[1] = -7000.0
    sdY[1] = 33140.0
    sdZ[1] = 320.0
    sdFtFid[1] = 0x00003511
    sdX[2] = 33500.0
    sdY[2] = 13580.0
    sdZ[2] = 240.0
    sdFtFid[2] = 0x00003513
    sdX[3] = 28000.0
    sdY[3] = -7980.0
    sdZ[3] = 0.0
    sdFtFid[3] = 0x00003514
    sdX[4] = 33500.0
    sdY[4] = -6980.0
    sdZ[4] = 0.0
    sdFtFid[4] = 0x00003515
    sdX[5] = 25500.0
    sdY[5] = -11480.0
    sdZ[5] = 0.0
    sdFtFid[5] = 0x00003516
    sdX[6] = 29000.0
    sdY[6] = -1980.0
    sdZ[6] = 0.0
    sdFtFid[6] = 0x00003517
    sdX[7] = -24500.0
    sdY[7] = -7480.0
    sdZ[7] = 120.0
    sdFtFid[7] = 0x00003518
    sdX[8] = -31000.0
    sdY[8] = 31020.0
    sdZ[8] = 280.0
    sdFtFid[8] = 0x00003519
    sdX[9] = -19500.0
    sdY[9] = -31480.0
    sdZ[9] = 40.0
    sdFtFid[9] = 0x0000351A
    sdX[10] = -6400.0
    sdY[10] = 32940.0
    sdZ[10] = -3000.0
    sdFtFid[10] = 0x00003511

    int movePlayerToFtFid = 0
    int sIdx = 0
    while sIdx < 11
        ObjectReference sdRef = Game.GetFormFromFile(0x00003500 + sIdx, "Vault13Chronicles.esp") as ObjectReference
        if sdRef != None
            if sIdx == 10
                if !sdRef.IsDisabled()
                    sdRef.Disable(false)
                endif
                if Math.Abs(sdRef.GetPositionZ() - sdZ[sIdx]) > 10.0
                    sdRef.SetPosition(sdX[sIdx], sdY[sIdx], sdZ[sIdx])
                endif
                ObjectReference oldCaveTerm = Game.GetFormFromFile(0x00002230, "Vault13Chronicles.esp") as ObjectReference
                if oldCaveTerm != None && !oldCaveTerm.IsDisabled()
                    oldCaveTerm.SetPosition(850.0, -4220.0, -3000.0)
                    oldCaveTerm.Disable(false)
                endif
                ObjectReference oldCaveDeskRef = Game.GetFormFromFile(0x00030405, "Vault13Chronicles.esp") as ObjectReference
                if oldCaveDeskRef != None && !oldCaveDeskRef.IsDisabled()
                    oldCaveDeskRef.SetPosition(850.0, -4220.0, -3000.0)
                    oldCaveDeskRef.Disable(false)
                endif
            elseif Math.Abs(sdRef.GetPositionX() - sdX[sIdx]) > 10.0 || Math.Abs(sdRef.GetPositionY() - sdY[sIdx]) > 10.0 || Math.Abs(sdRef.GetPositionZ() - sdZ[sIdx]) > 10.0
                if playerInExt && player.GetDistance(sdRef) < 950.0
                    movePlayerToFtFid = sdFtFid[sIdx]
                endif
                sdRef.SetPosition(sdX[sIdx], sdY[sIdx], sdZ[sIdx])
                sdRef.SetAngle(0.0, 0.0, 0.0)
            endif
        endif
        sIdx += 1
    endwhile

    if movePlayerToFtFid != 0 && player != None
        ObjectReference dstFt = Game.GetFormFromFile(movePlayerToFtFid, "Vault13Chronicles.esp") as ObjectReference
        if dstFt != None
            player.MoveTo(dstFt, 0.0, 0.0, 0.0, true)
        endif
    endif

    ; 3. Synchronize all 31 Pip-Boy MapMarkers (0x00003410..0x0000342E) across the full 20x20 (400-cell) worldspace
    float[] mkX = new float[31]
    float[] mkY = new float[31]
    float[] mkZ = new float[31]
    mkX[0] = -7000.0
    mkY[0] = 33380.0
    mkZ[0] = 320.0
    mkX[1] = -6400.0
    mkY[1] = 32980.0
    mkZ[1] = 320.0
    mkX[2] = 6500.0
    mkY[2] = 23500.0
    mkZ[2] = 160.0
    mkX[3] = 33500.0
    mkY[3] = 13500.0
    mkZ[3] = 240.0
    mkX[4] = 28000.0
    mkY[4] = -8000.0
    mkZ[4] = 0.0
    mkX[5] = 33500.0
    mkY[5] = -7000.0
    mkZ[5] = 0.0
    mkX[6] = 25500.0
    mkY[6] = -11500.0
    mkZ[6] = 0.0
    mkX[7] = 29000.0
    mkY[7] = -2000.0
    mkZ[7] = 0.0
    mkX[8] = -24500.0
    mkY[8] = -7500.0
    mkZ[8] = 120.0
    mkX[9] = -31000.0
    mkY[9] = 31000.0
    mkZ[9] = 280.0
    mkX[10] = -19500.0
    mkY[10] = -31500.0
    mkZ[10] = 40.0
    mkX[11] = -18000.0
    mkY[11] = 33500.0
    mkZ[11] = 320.0
    mkX[12] = 7500.0
    mkY[12] = 5500.0
    mkZ[12] = 80.0
    mkX[13] = -3500.0
    mkY[13] = -13500.0
    mkZ[13] = 80.0
    mkX[14] = 21500.0
    mkY[14] = 18500.0
    mkZ[14] = 200.0
    mkX[15] = 31500.0
    mkY[15] = -33280.0
    mkZ[15] = 120.0
    mkX[16] = -5600.0
    mkY[16] = -32200.0
    mkZ[16] = 40.0
    mkX[17] = -31500.0
    mkY[17] = 16500.0
    mkZ[17] = 160.0
    mkX[18] = 10500.0
    mkY[18] = -15500.0
    mkZ[18] = 48.0
    mkX[19] = -20000.0
    mkY[19] = 19500.0
    mkZ[19] = 160.0
    mkX[20] = 20000.0
    mkY[20] = -33500.0
    mkZ[20] = 160.0
    mkX[21] = 20500.0
    mkY[21] = 5000.0
    mkZ[21] = 80.0
    mkX[22] = 5500.0
    mkY[22] = -4800.0
    mkZ[22] = 80.0
    mkX[23] = 16000.0
    mkY[23] = 34500.0
    mkZ[23] = 160.0
    mkX[24] = 26500.0
    mkY[24] = 33500.0
    mkZ[24] = 200.0
    mkX[25] = 35000.0
    mkY[25] = 24500.0
    mkZ[25] = 200.0
    mkX[26] = -18500.0
    mkY[26] = 6500.0
    mkZ[26] = 80.0
    mkX[27] = -5500.0
    mkY[27] = 13000.0
    mkZ[27] = 80.0
    mkX[28] = -4000.0
    mkY[28] = 2000.0
    mkZ[28] = 80.0
    mkX[29] = -15000.0
    mkY[29] = -18500.0
    mkZ[29] = 102.0
    mkX[30] = 8500.0
    mkY[30] = -28000.0
    mkZ[30] = 40.0

    int mIdx = 0
    while mIdx < 31
        ObjectReference mkRef = Game.GetFormFromFile(0x00003410 + mIdx, "Vault13Chronicles.esp") as ObjectReference
        if mkRef != None
            if Math.Abs(mkRef.GetPositionX() - mkX[mIdx]) > 10.0 || Math.Abs(mkRef.GetPositionY() - mkY[mIdx]) > 10.0 || Math.Abs(mkRef.GetPositionZ() - mkZ[mIdx]) > 10.0
                mkRef.SetPosition(mkX[mIdx], mkY[mIdx], mkZ[mIdx])
                mkRef.SetAngle(0.0, 0.0, 0.0)
            endif
        endif
        mIdx += 1
    endwhile

    ; 4. Synchronize 28 Roaming Wasteland Creatures (0x00003580..0x0000359B) and 5 Settlement Ambient Actors
    float[] ecX = new float[28]
    float[] ecY = new float[28]
    float[] ecZ = new float[28]
    ecX[0] = -2800.0
    ecY[0] = 30400.0
    ecZ[0] = 126.0
    ecX[1] = -800.0
    ecY[1] = 29000.0
    ecZ[1] = 246.0
    ecX[2] = 1400.0
    ecY[2] = 27600.0
    ecZ[2] = 182.0
    ecX[3] = 27200.0
    ecY[3] = 16200.0
    ecZ[3] = 334.0
    ecX[4] = 28600.0
    ecY[4] = 15600.0
    ecZ[4] = 326.0
    ecX[5] = 30200.0
    ecY[5] = 14800.0
    ecZ[5] = 246.0
    ecX[6] = 25600.0
    ecY[6] = -4600.0
    ecZ[6] = 6.0
    ecX[7] = 31200.0
    ecY[7] = -4600.0
    ecZ[7] = 6.0
    ecX[8] = 26200.0
    ecY[8] = -9600.0
    ecZ[8] = 6.0
    ecX[9] = 31000.0
    ecY[9] = -9200.0
    ecZ[9] = 6.0
    ecX[10] = 29500.0
    ecY[10] = -12400.0
    ecZ[10] = 6.0
    ecX[11] = 22200.0
    ecY[11] = -6400.0
    ecZ[11] = 70.0
    ecX[12] = -26500.0
    ecY[12] = 24500.0
    ecZ[12] = 246.0
    ecX[13] = -30550.0
    ecY[13] = 30520.0
    ecZ[13] = 286.0
    ecX[14] = -25000.0
    ecY[14] = -800.0
    ecZ[14] = 398.0
    ecX[15] = -14200.0
    ecY[15] = -26800.0
    ecZ[15] = 78.0
    ecX[16] = -3850.0
    ecY[16] = 29600.0
    ecZ[16] = 307.0
    ecX[17] = -1900.0
    ecY[17] = 28000.0
    ecZ[17] = 244.0
    ecX[18] = 400.0
    ecY[18] = 27000.0
    ecZ[18] = 238.0
    ecX[19] = 2200.0
    ecY[19] = 27200.0
    ecZ[19] = 118.0
    ecX[20] = 11800.0
    ecY[20] = 28500.0
    ecZ[20] = 206.0
    ecX[21] = 14200.0
    ecY[21] = 14800.0
    ecZ[21] = 22.0
    ecX[22] = 27800.0
    ecY[22] = 15900.0
    ecZ[22] = 334.0
    ecX[23] = 29500.0
    ecY[23] = 21500.0
    ecZ[23] = 566.0
    ecX[24] = 30200.0
    ecY[24] = 21900.0
    ecZ[24] = 598.0
    ecX[25] = -14500.0
    ecY[25] = 14500.0
    ecZ[25] = 78.0
    ecX[26] = 17500.0
    ecY[26] = -21500.0
    ecZ[26] = 102.0
    ecX[27] = 25500.0
    ecY[27] = -25500.0
    ecZ[27] = 534.0

    int ecI = 0
    while ecI < 28
        Actor ecA = Game.GetFormFromFile(0x00003580 + ecI, "Vault13Chronicles.esp") as Actor
        if ecA != None && !ecA.IsDead()
            float curEcX = ecA.GetPositionX()
            float curEcY = ecA.GetPositionY()
            bool trappedInBunker = (curEcX >= 27570.0 && curEcX <= 28550.0 && curEcY >= -8040.0 && curEcY <= -7220.0) || (curEcX >= 33070.0 && curEcX <= 34050.0 && curEcY >= -7040.0 && curEcY <= -6220.0) || (curEcX >= 25070.0 && curEcX <= 26050.0 && curEcY >= -11540.0 && curEcY <= -10720.0) || (curEcX >= 28570.0 && curEcX <= 29550.0 && curEcY >= -2040.0 && curEcY <= -1220.0)
            if trappedInBunker || (!ecA.IsInCombat() && (Math.Abs(curEcX - ecX[ecI]) > 95.0 || Math.Abs(curEcY - ecY[ecI]) > 95.0 || Math.Abs(ecA.GetPositionZ() - ecZ[ecI]) > 20.0))
                ecA.SetPosition(ecX[ecI], ecY[ecI], ecZ[ecI])
            endif
        endif
        ecI += 1
    endwhile

    int[] ambFids = new int[5]
    float[] ambX = new float[5]
    float[] ambY = new float[5]
    float[] ambZ = new float[5]
    ambFids[0] = 0x000035B0
    ambX[0] = 6880.0
    ambY[0] = 22380.0
    ambZ[0] = 160.0
    ambFids[1] = 0x000035B1
    ambX[1] = 7060.0
    ambY[1] = 22440.0
    ambZ[1] = 160.0
    ambFids[2] = 0x000035B2
    ambX[2] = 7020.0
    ambY[2] = 22280.0
    ambZ[2] = 160.0
    ambFids[3] = 0x000035C3
    ambX[3] = 5890.0
    ambY[3] = 5830.0
    ambZ[3] = 80.0
    ambFids[4] = 0x000035CD
    ambX[4] = -1950.0
    ambY[4] = -12550.0
    ambZ[4] = 80.0
    int aIdx = 0
    while aIdx < 5
        Actor ambAct = Game.GetFormFromFile(ambFids[aIdx], "Vault13Chronicles.esp") as Actor
        if ambAct != None && !ambAct.IsDead() && !ambAct.IsDisabled() && !ambAct.IsInCombat()
            if Math.Abs(ambAct.GetPositionX() - ambX[aIdx]) > 120.0 || Math.Abs(ambAct.GetPositionY() - ambY[aIdx]) > 120.0
                ambAct.SetPosition(ambX[aIdx], ambY[aIdx], ambZ[aIdx])
            endif
        endif
        aIdx += 1
    endwhile
    Quest junktownQ = Game.GetFormFromFile(0x00010000, "Vault13Chronicles.esp") as Quest
    V13SideQuestJunktownScript junktownS = junktownQ as V13SideQuestJunktownScript
    Actor dogShady = Game.GetFormFromFile(0x000035B3, "Vault13Chronicles.esp") as Actor
    if dogShady != None && !dogShady.IsDead() && !dogShady.IsInCombat()
        if junktownS == None || !junktownS.IsDogmeatRecruited()
            if Math.Abs(dogShady.GetPositionX() - 6700.0) > 120.0 || Math.Abs(dogShady.GetPositionY() - 23500.0) > 120.0
                dogShady.SetPosition(6700.0, 23500.0, 160.0)
            endif
        endif
    endif

    int[] npcFids = new int[10]
    float[] npcX = new float[10]
    float[] npcY = new float[10]
    float[] npcZ = new float[10]
    float[] npcAng = new float[10]
    npcFids[0] = 0x000035A0
    npcX[0] = 6350.0
    npcY[0] = 23590.0
    npcZ[0] = 160.0
    npcAng[0] = 180.0
    npcFids[1] = 0x000035C0
    npcX[1] = 8980.0
    npcY[1] = 5750.0
    npcZ[1] = 80.0
    npcAng[1] = 270.0
    npcFids[2] = 0x000035C1
    npcX[2] = 5950.0
    npcY[2] = 3650.0
    npcZ[2] = 80.0
    npcAng[2] = 45.0
    npcFids[3] = 0x000035C7
    npcX[3] = -1650.0
    npcY[3] = -14500.0
    npcZ[3] = 80.0
    npcAng[3] = 270.0
    npcFids[4] = 0x000035C8
    npcX[4] = -1650.0
    npcY[4] = -13000.0
    npcZ[4] = 80.0
    npcAng[4] = 270.0
    npcFids[5] = 0x000035D6
    npcX[5] = -2200.0
    npcY[5] = -34400.0
    npcZ[5] = 40.0
    npcAng[5] = 0.0
    npcFids[6] = 0x000035E6
    npcX[6] = -3500.0
    npcY[6] = -15750.0
    npcZ[6] = 80.0
    npcAng[6] = 0.0
    npcFids[7] = 0x000035E7
    npcX[7] = -5400.0
    npcY[7] = -11800.0
    npcZ[7] = 80.0
    npcAng[7] = 135.0
    WorldSpace ws2161 = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    ObjectReference ftLh = Game.GetFormFromFile(0x00003518, "Vault13Chronicles.esp") as ObjectReference
    if ftLh != None
        if Math.Abs(ftLh.GetPositionX() - (-24500.0)) > 4.0 || Math.Abs(ftLh.GetPositionY() - (-7680.0)) > 4.0 || Math.Abs(ftLh.GetPositionZ() - 120.0) > 4.0
            ftLh.SetPosition(-24500.0, -7680.0, 120.0)
            ftLh.SetAngle(0.0, 0.0, 0.0)
        endif
    endif
    ObjectReference ftGlow = Game.GetFormFromFile(0x0000351F, "Vault13Chronicles.esp") as ObjectReference
    if ftGlow != None
        if Math.Abs(ftGlow.GetPositionX() - 31500.0) > 4.0 || Math.Abs(ftGlow.GetPositionY() - (-33850.0)) > 4.0 || Math.Abs(ftGlow.GetPositionZ() - 120.0) > 4.0
            ftGlow.SetPosition(31500.0, -33850.0, 120.0)
            ftGlow.SetAngle(0.0, 0.0, 0.0)
        endif
    endif
    npcFids[8] = 0x000035D0
    npcX[8] = -24660.0
    npcY[8] = -7840.0
    npcZ[8] = 124.0
    npcAng[8] = 150.0
    npcFids[9] = 0x000035D1
    npcX[9] = -24340.0
    npcY[9] = -7840.0
    npcZ[9] = 124.0
    npcAng[9] = 210.0
    ObjectReference ftJk = Game.GetFormFromFile(0x0000351C, "Vault13Chronicles.esp") as ObjectReference
    int nIdx = 0
    while nIdx < 10
        Actor sNpc = Game.GetFormFromFile(npcFids[nIdx], "Vault13Chronicles.esp") as Actor
        if sNpc != None && !sNpc.IsDead() && !sNpc.IsDisabled() && !sNpc.IsInCombat() && !sNpc.IsTalking()
            float npcPosZ = sNpc.GetPositionZ()
            float minAllowedZ = npcZ[nIdx] - 8.0
            if nIdx == 8 || nIdx == 9
                minAllowedZ = 96.0
            endif
            if Math.Abs(sNpc.GetPositionX() - npcX[nIdx]) > 40.0 || Math.Abs(sNpc.GetPositionY() - npcY[nIdx]) > 40.0 || npcPosZ < minAllowedZ || npcPosZ > (npcZ[nIdx] + 18.0)
                if (nIdx == 8 || nIdx == 9) && ftLh != None
                    sNpc.MoveTo(ftLh, npcX[nIdx] - (-24500.0), npcY[nIdx] - (-7680.0), 2.0, false)
                elseif (nIdx == 1 || nIdx == 2) && ftJk != None
                    sNpc.MoveTo(ftJk, npcX[nIdx] - 7500.0, npcY[nIdx] - 5500.0, 0.0, false)
                else
                    sNpc.SetPosition(npcX[nIdx], npcY[nIdx], npcZ[nIdx])
                endif
                sNpc.SetAngle(0.0, 0.0, npcAng[nIdx])
                sNpc.EvaluatePackage(true)
            elseif sNpc.Is3DLoaded()
                float angDiff = Math.Abs(sNpc.GetAngleZ() - npcAng[nIdx])
                if angDiff > 35.0 && angDiff < 325.0
                    sNpc.SetAngle(0.0, 0.0, npcAng[nIdx])
                endif
            endif
        endif
        nIdx += 1
    endwhile
    Actor legacyDecker = Game.GetFormFromFile(0x000035E8, "Vault13Chronicles.esp") as Actor
    if legacyDecker != None && !legacyDecker.IsDisabled()
        legacyDecker.DisableNoWait()
    endif
    Actor legacyKane = Game.GetFormFromFile(0x000035E9, "Vault13Chronicles.esp") as Actor
    if legacyKane != None && !legacyKane.IsDisabled()
        legacyKane.DisableNoWait()
    endif

    ; 5. Synchronize Z elevation for 44 Wilderness Fauna (0x00003700..0x0000372B) on ongoing saves
    float[] wcZ = new float[44]
    wcZ[0] = 446.0
    wcZ[1] = 446.0
    wcZ[2] = 446.0
    wcZ[3] = 206.0
    wcZ[4] = 206.0
    wcZ[5] = 206.0
    wcZ[6] = 262.0
    wcZ[7] = 262.0
    wcZ[8] = 262.0
    wcZ[9] = 398.0
    wcZ[10] = 398.0
    wcZ[11] = 398.0
    wcZ[12] = 142.0
    wcZ[13] = 142.0
    wcZ[14] = 142.0
    wcZ[15] = 166.0
    wcZ[16] = 118.0
    wcZ[17] = 158.0
    wcZ[18] = 134.0
    wcZ[19] = 134.0
    wcZ[20] = 134.0
    wcZ[21] = 94.0
    wcZ[22] = 94.0
    wcZ[23] = 94.0
    wcZ[24] = 78.0
    wcZ[25] = 78.0
    wcZ[26] = 78.0
    wcZ[27] = 150.0
    wcZ[28] = 150.0
    wcZ[29] = 150.0
    wcZ[30] = 174.0
    wcZ[31] = 230.0
    wcZ[32] = 198.0
    wcZ[33] = 206.0
    wcZ[34] = 206.0
    wcZ[35] = 206.0
    wcZ[36] = 102.0
    wcZ[37] = 102.0
    wcZ[38] = 102.0
    wcZ[39] = 102.0
    wcZ[40] = 102.0
    wcZ[41] = 102.0
    wcZ[42] = 526.0
    wcZ[43] = 606.0
    int wIdx = 0
    while wIdx < 44
        Actor wcA = Game.GetFormFromFile(0x00003700 + wIdx, "Vault13Chronicles.esp") as Actor
        if wcA != None && !wcA.IsDead() && !wcA.IsDisabled() && !wcA.IsInCombat()
            if Math.Abs(wcA.GetPositionZ() - wcZ[wIdx]) > 20.0
                wcA.SetPosition(wcA.GetPositionX(), wcA.GetPositionY(), wcZ[wIdx])
            endif
        endif
        wIdx += 1
    endwhile

    ; 6. Synchronize Z elevation for 11 Desert Encounter Actors (0x00003642..0x0000364C) & 3 Containers (0x00003650..0x00003652)
    float[] encZ = new float[11]
    encZ[0] = 118.0
    encZ[1] = 118.0
    encZ[2] = 150.0
    encZ[3] = 150.0
    encZ[4] = 190.0
    encZ[5] = 182.0
    encZ[6] = 182.0
    encZ[7] = 118.0
    encZ[8] = 142.0
    encZ[9] = 102.0
    encZ[10] = 102.0
    int eIdx = 0
    while eIdx < 11
        Actor encA = Game.GetFormFromFile(0x00003642 + eIdx, "Vault13Chronicles.esp") as Actor
        if encA != None && !encA.IsDead() && !encA.IsDisabled() && !encA.IsInCombat()
            if Math.Abs(encA.GetPositionZ() - encZ[eIdx]) > 16.0
                encA.SetPosition(encA.GetPositionX(), encA.GetPositionY(), encZ[eIdx])
            endif
        endif
        eIdx += 1
    endwhile
    float[] contZ = new float[3]
    contZ[0] = 112.0
    contZ[1] = 176.0
    contZ[2] = 96.0
    int cZIdx = 0
    while cZIdx < 3
        ObjectReference cRef = Game.GetFormFromFile(0x00003650 + cZIdx, "Vault13Chronicles.esp") as ObjectReference
        if cRef != None && Math.Abs(cRef.GetPositionZ() - contZ[cZIdx]) > 8.0
            cRef.SetPosition(cRef.GetPositionX(), cRef.GetPositionY(), contZ[cZIdx])
        endif
        cZIdx += 1
    endwhile
EndFunction

Function UpdateSouthernCaliforniaMapMarkers()
    Actor player = Game.GetPlayer()
    if player == None
        return
    endif

    int[] allModCells = new int[13]
    allModCells[0] = 0x00002000
    allModCells[1] = 0x00002100
    allModCells[2] = 0x00002200
    allModCells[3] = 0x00002500
    allModCells[4] = 0x00002700
    allModCells[5] = 0x00002800
    allModCells[6] = 0x00002900
    allModCells[7] = 0x00002A00
    allModCells[8] = 0x00002B00
    allModCells[9] = 0x00002C00
    allModCells[10] = 0x00002D00
    allModCells[11] = 0x00002E00
    allModCells[12] = 0x00002F00
    int cIdx = 0
    while cIdx < 13
        Cell modC = Game.GetFormFromFile(allModCells[cIdx], "Vault13Chronicles.esp") as Cell
        if modC != None
            modC.EnableFastTravel(true)
        endif
        cIdx += 1
    endwhile

    Cell pCell = player.GetParentCell()
    Cell c2100 = Game.GetFormFromFile(0x00002100, "Vault13Chronicles.esp") as Cell
    Cell c2200 = Game.GetFormFromFile(0x00002200, "Vault13Chronicles.esp") as Cell
    Cell c2500 = Game.GetFormFromFile(0x00002500, "Vault13Chronicles.esp") as Cell
    Cell c2800 = Game.GetFormFromFile(0x00002800, "Vault13Chronicles.esp") as Cell
    Cell c2900 = Game.GetFormFromFile(0x00002900, "Vault13Chronicles.esp") as Cell
    Cell c2A00 = Game.GetFormFromFile(0x00002A00, "Vault13Chronicles.esp") as Cell
    Cell c2B00 = Game.GetFormFromFile(0x00002B00, "Vault13Chronicles.esp") as Cell
    Cell c2C00 = Game.GetFormFromFile(0x00002C00, "Vault13Chronicles.esp") as Cell
    Cell c2D00 = Game.GetFormFromFile(0x00002D00, "Vault13Chronicles.esp") as Cell
    Cell c2E00 = Game.GetFormFromFile(0x00002E00, "Vault13Chronicles.esp") as Cell
    Cell c2F00 = Game.GetFormFromFile(0x00002F00, "Vault13Chronicles.esp") as Cell

    Quest q2 = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as Quest
    Quest q3 = Game.GetFormFromFile(0x00006002, "Vault13Chronicles.esp") as Quest
    Quest q4 = Game.GetFormFromFile(0x00007000, "Vault13Chronicles.esp") as Quest
    Quest q5 = Game.GetFormFromFile(0x00008000, "Vault13Chronicles.esp") as Quest

    int q1Stg = Self.GetStage()
    int q2Stg = 0
    if q2 != None
        q2Stg = q2.GetStage()
    endif
    int q3Stg = 0
    if q3 != None
        q3Stg = q3.GetStage()
    endif
    int q4Stg = 0
    if q4 != None
        q4Stg = q4.GetStage()
    endif
    int q5Stg = 0
    if q5 != None
        q5Stg = q5.GetStage()
    endif

    WorldSpace v13World = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    bool inExtWorld = (v13World != None && player.GetWorldSpace() == v13World)

    ObjectReference mk3412 = Game.GetFormFromFile(0x00003412, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk3413 = Game.GetFormFromFile(0x00003413, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk3414 = Game.GetFormFromFile(0x00003414, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk3415 = Game.GetFormFromFile(0x00003415, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk3416 = Game.GetFormFromFile(0x00003416, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk3417 = Game.GetFormFromFile(0x00003417, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk3418 = Game.GetFormFromFile(0x00003418, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk3419 = Game.GetFormFromFile(0x00003419, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk341A = Game.GetFormFromFile(0x0000341A, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk341C = Game.GetFormFromFile(0x0000341C, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk341D = Game.GetFormFromFile(0x0000341D, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk341E = Game.GetFormFromFile(0x0000341E, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk341F = Game.GetFormFromFile(0x0000341F, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk3420 = Game.GetFormFromFile(0x00003420, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk3421 = Game.GetFormFromFile(0x00003421, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk3422 = Game.GetFormFromFile(0x00003422, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk3423 = Game.GetFormFromFile(0x00003423, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk3424 = Game.GetFormFromFile(0x00003424, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk3425 = Game.GetFormFromFile(0x00003425, "Vault13Chronicles.esp") as ObjectReference
    ObjectReference mk3426 = Game.GetFormFromFile(0x00003426, "Vault13Chronicles.esp") as ObjectReference

    if (c2100 != None && pCell == c2100) || (c2200 != None && pCell == c2200) || inExtWorld || q1Stg >= 20
        visitedV13 = true
    endif
    if (c2500 != None && pCell == c2500) || (mk3412 != None && mk3412.CanFastTravelToMarker()) || (inExtWorld && mk3412 != None && player.GetDistance(mk3412) < 850.0) || q1Stg >= 30
        if !visitedShadyPass && mk3412 != None && !mk3412.CanFastTravelToMarker() && ((c2500 != None && pCell == c2500) || inExtWorld)
            Game.RewardPlayerXP(25, false)
        endif
        visitedShadyPass = true
    endif
    if (c2500 != None && pCell == c2500 && player.GetPositionY() < -8400.0) || (mk3413 != None && mk3413.CanFastTravelToMarker()) || (inExtWorld && mk3413 != None && player.GetDistance(mk3413) < 850.0) || q1Stg >= 30
        if !visitedV15 && mk3413 != None && !mk3413.CanFastTravelToMarker() && ((c2500 != None && pCell == c2500) || inExtWorld)
            Game.RewardPlayerXP(25, false)
        endif
        visitedV15 = true
    endif
    if (c2A00 != None && pCell == c2A00) || (mk3414 != None && mk3414.CanFastTravelToMarker()) || (inExtWorld && mk3414 != None && player.GetDistance(mk3414) < 850.0) || q2Stg >= 21
        if !visitedNecroSub && mk3414 != None && !mk3414.CanFastTravelToMarker() && ((c2A00 != None && pCell == c2A00) || inExtWorld)
            Game.RewardPlayerXP(25, false)
        endif
        visitedNecroSub = true
    endif
    if (c2E00 != None && pCell == c2E00) || (mk3415 != None && mk3415.CanFastTravelToMarker()) || (inExtWorld && mk3415 != None && player.GetDistance(mk3415) < 850.0) || q2Stg >= 23
        if !visitedHallDead && mk3415 != None && !mk3415.CanFastTravelToMarker() && ((c2E00 != None && pCell == c2E00) || inExtWorld)
            Game.RewardPlayerXP(25, false)
        endif
        visitedHallDead = true
    endif
    if (c2F00 != None && pCell == c2F00) || (mk3416 != None && mk3416.CanFastTravelToMarker()) || (inExtWorld && mk3416 != None && player.GetDistance(mk3416) < 850.0) || q2Stg >= 25
        if !visitedNecroSewers && mk3416 != None && !mk3416.CanFastTravelToMarker() && ((c2F00 != None && pCell == c2F00) || inExtWorld)
            Game.RewardPlayerXP(25, false)
        endif
        visitedNecroSewers = true
    endif
    if (c2900 != None && pCell == c2900) || (mk3417 != None && mk3417.CanFastTravelToMarker()) || (inExtWorld && mk3417 != None && player.GetDistance(mk3417) < 850.0) || q2Stg >= 27
        if !visitedV12Watershed && mk3417 != None && !mk3417.CanFastTravelToMarker() && ((c2900 != None && pCell == c2900) || inExtWorld)
            Game.RewardPlayerXP(25, false)
        endif
        visitedV12Watershed = true
    endif
    if (c2B00 != None && pCell == c2B00) || (mk3418 != None && mk3418.CanFastTravelToMarker()) || (inExtWorld && mk3418 != None && player.GetDistance(mk3418) < 850.0) || q3Stg >= 30
        if !visitedLostHills && mk3418 != None && !mk3418.CanFastTravelToMarker() && ((c2B00 != None && pCell == c2B00) || inExtWorld)
            Game.RewardPlayerXP(25, false)
        endif
        visitedLostHills = true
    endif
    if (c2C00 != None && pCell == c2C00) || (mk3419 != None && mk3419.CanFastTravelToMarker()) || (inExtWorld && mk3419 != None && player.GetDistance(mk3419) < 850.0) || q4Stg >= 30
        if !visitedMariposa && mk3419 != None && !mk3419.CanFastTravelToMarker() && ((c2C00 != None && pCell == c2C00) || inExtWorld)
            Game.RewardPlayerXP(25, false)
        endif
        visitedMariposa = true
    endif
    if (c2D00 != None && pCell == c2D00) || (mk341A != None && mk341A.CanFastTravelToMarker()) || (inExtWorld && mk341A != None && player.GetDistance(mk341A) < 850.0) || q5Stg >= 30
        if !visitedCathedral && mk341A != None && !mk341A.CanFastTravelToMarker() && ((c2D00 != None && pCell == c2D00) || inExtWorld)
            Game.RewardPlayerXP(25, false)
        endif
        visitedCathedral = true
    endif
    if (c2800 != None && pCell == c2800) || (mk341F != None && mk341F.CanFastTravelToMarker()) || (inExtWorld && mk341F != None && player.GetDistance(mk341F) < 850.0)
        if !visitedWestTek && mk341F != None && !mk341F.CanFastTravelToMarker() && ((c2800 != None && pCell == c2800) || inExtWorld)
            Game.RewardPlayerXP(25, false)
        endif
        visitedWestTek = true
    endif

    if IsPlayerInAny2161Cell() || worldMap2161Synced
        SetSingleMapMarkerState(0x00003410, visitedV13, true)
        SetSingleMapMarkerState(0x00003411, visitedV13, true)
        SetSingleMapMarkerState(0x00003412, visitedShadyPass, true)
        SetSingleMapMarkerState(0x00003413, visitedV15, true)
        SetSingleMapMarkerState(0x00003414, visitedNecroSub, true)
        SetSingleMapMarkerState(0x00003415, visitedHallDead, true)
        SetSingleMapMarkerState(0x00003416, visitedNecroSewers, true)
        SetSingleMapMarkerState(0x00003417, visitedV12Watershed, true)
        SetSingleMapMarkerState(0x00003418, visitedLostHills, true)
        SetSingleMapMarkerState(0x00003419, visitedMariposa, true)
        SetSingleMapMarkerState(0x0000341A, visitedCathedral, true)
        SetSingleMapMarkerState(0x0000341B, (bunkerVisited || visitedV13), true)
        SetSingleMapMarkerState(0x0000341C, (mk341C != None && mk341C.CanFastTravelToMarker()), true)
        SetSingleMapMarkerState(0x0000341D, (mk341D != None && mk341D.CanFastTravelToMarker()), true)
        SetSingleMapMarkerState(0x0000341E, (mk341E != None && mk341E.CanFastTravelToMarker()), true)
        SetSingleMapMarkerState(0x0000341F, (visitedWestTek || (mk341F != None && mk341F.CanFastTravelToMarker())), true)
        SetSingleMapMarkerState(0x00003420, (mk3420 != None && mk3420.CanFastTravelToMarker()), true)
        SetSingleMapMarkerState(0x00003421, (mk3421 != None && mk3421.CanFastTravelToMarker()), true)
        SetSingleMapMarkerState(0x00003422, (mk3422 != None && mk3422.CanFastTravelToMarker()), true)
        SetSingleMapMarkerState(0x00003423, (mk3423 != None && mk3423.CanFastTravelToMarker()), true)
        SetSingleMapMarkerState(0x00003424, (mk3424 != None && mk3424.CanFastTravelToMarker()), true)
        SetSingleMapMarkerState(0x00003425, (mk3425 != None && mk3425.CanFastTravelToMarker()), true)
        SetSingleMapMarkerState(0x00003426, (mk3426 != None && mk3426.CanFastTravelToMarker()), true)
        int extMkFid = 0x00003427
        while extMkFid <= 0x0000342E
            ObjectReference extMk = Game.GetFormFromFile(extMkFid, "Vault13Chronicles.esp") as ObjectReference
            bool bExtVis = (extMk != None && (extMk.CanFastTravelToMarker() || (inExtWorld && player.GetDistance(extMk) < 950.0)))
            SetSingleMapMarkerState(extMkFid, bExtVis, true)
            extMkFid += 1
        endwhile
    endif
    SetSingleMapMarkerState(0x0000300A, visitedV13, visitedV13)
EndFunction

bool Function IsPlayerInAny2161Cell()
    Actor player = Game.GetPlayer()
    if player == None
        return false
    endif
    WorldSpace v13World = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if v13World != None && player.GetWorldSpace() == v13World
        return true
    endif
    Cell pCell = player.GetParentCell()
    if pCell == None
        return false
    endif
    int[] cells2161 = new int[13]
    cells2161[0] = 0x00002100
    cells2161[1] = 0x00002200
    cells2161[2] = 0x00002500
    cells2161[3] = 0x00002700
    cells2161[4] = 0x00002800
    cells2161[5] = 0x00002900
    cells2161[6] = 0x00002A00
    cells2161[7] = 0x00002B00
    cells2161[8] = 0x00002C00
    cells2161[9] = 0x00002D00
    cells2161[10] = 0x00002E00
    cells2161[11] = 0x00002F00
    cells2161[12] = 0x00002D80
    int idx = 0
    while idx < 13
        Cell c = Game.GetFormFromFile(cells2161[idx], "Vault13Chronicles.esp") as Cell
        if c != None && pCell == c
            return true
        endif
        idx += 1
    endwhile
    return false
EndFunction

bool Function IsPlayerInMnemosyneCell()
    Actor player = Game.GetPlayer()
    if player == None
        return false
    endif
    Cell mnemoCell = Game.GetFormFromFile(0x00002000, "Vault13Chronicles.esp") as Cell
    return (mnemoCell != None && player.GetParentCell() == mnemoCell)
EndFunction

Function BindRadioQuestActive()
    ObjectReference kHubTx = Game.GetFormFromFile(0x0000321F, "Vault13Chronicles.esp") as ObjectReference
    if kHubTx != None && kHubTx.IsDisabled()
        kHubTx.EnableNoWait()
    endif
    Quest radioQ = Game.GetFormFromFile(0x00008510, "Vault13Chronicles.esp") as Quest
    if radioQ != None
        if !radioQ.IsRunning()
            radioQ.Start()
        endif
        if radioQ.GetStage() < 10
            radioQ.SetStage(10)
        endif
        V13RadioQuestScript rScript = radioQ as V13RadioQuestScript
        if rScript != None
            rScript.SyncRadioEnvironment()
        endif
    endif
    Quest shadyQ = Game.GetFormFromFile(0x00009500, "Vault13Chronicles.esp") as Quest
    if shadyQ != None
        if shadyQ.IsCompleted() || shadyQ.GetStage() >= 40 || shadyQ.IsStageDone(40)
            if !shadyQ.IsCompleted()
                shadyQ.CompleteAllObjectives()
                shadyQ.CompleteQuest()
            endif
        else
            if !shadyQ.IsRunning()
                shadyQ.Start()
            endif
            if shadyQ.GetStage() < 10
                shadyQ.SetStage(10)
            endif
        endif
        V13SideQuestShadySandsScript shadyS = shadyQ as V13SideQuestShadySandsScript
        if shadyS != None
            shadyS.SetupShadySandsListeners()
        endif
    endif
    Quest junktownQ = Game.GetFormFromFile(0x00010000, "Vault13Chronicles.esp") as Quest
    if junktownQ != None
        V13SideQuestJunktownScript junktownS = junktownQ as V13SideQuestJunktownScript
        if junktownS != None
            junktownS.SyncDogmeatWithPlayer()
            junktownS.CheckDogmeatProximity()
        endif
    endif
    Quest tardisQ = Game.GetFormFromFile(0x00015000, "Vault13Chronicles.esp") as Quest
    if tardisQ != None
        if tardisQ.IsCompleted() || tardisQ.GetStage() >= 30 || tardisQ.IsStageDone(30)
            if !tardisQ.IsCompleted()
                tardisQ.CompleteAllObjectives()
                tardisQ.CompleteQuest()
            endif
        else
            if !tardisQ.IsRunning()
                tardisQ.Start()
            endif
            if tardisQ.GetStage() < 10
                tardisQ.SetStage(10)
            endif
        endif
        V13SideQuestTardisScript tardisS = tardisQ as V13SideQuestTardisScript
        if tardisS != None
            tardisS.SetupTardisListeners()
        endif
    endif
    Quest nukaQ = Game.GetFormFromFile(0x00016000, "Vault13Chronicles.esp") as Quest
    if nukaQ != None
        if nukaQ.IsCompleted() || nukaQ.GetStage() >= 30 || nukaQ.IsStageDone(30)
            if !nukaQ.IsCompleted()
                nukaQ.CompleteAllObjectives()
                nukaQ.CompleteQuest()
            endif
        else
            if !nukaQ.IsRunning()
                nukaQ.Start()
            endif
            if nukaQ.GetStage() < 10
                nukaQ.SetStage(10)
            endif
            V13SideQuestTardisScript nukaS = nukaQ as V13SideQuestTardisScript
            if nukaS != None
                nukaS.SetupTardisListeners()
            endif
        endif
    endif
    Quest alienQ = Game.GetFormFromFile(0x00017000, "Vault13Chronicles.esp") as Quest
    if alienQ != None
        if alienQ.IsCompleted() || alienQ.GetStage() >= 30 || alienQ.IsStageDone(30)
            if !alienQ.IsCompleted()
                alienQ.CompleteAllObjectives()
                alienQ.CompleteQuest()
            endif
        else
            if !alienQ.IsRunning()
                alienQ.Start()
            endif
            if alienQ.GetStage() < 10
                alienQ.SetStage(10)
            endif
            V13SideQuestTardisScript alienS = alienQ as V13SideQuestTardisScript
            if alienS != None
                alienS.SetupTardisListeners()
            endif
        endif
    endif
    Quest gfQ = Game.GetFormFromFile(0x0001B000, "Vault13Chronicles.esp") as Quest
    if gfQ != None
        if gfQ.IsCompleted() || gfQ.GetStage() >= 30 || gfQ.IsStageDone(30)
            if !gfQ.IsCompleted()
                gfQ.CompleteAllObjectives()
                gfQ.CompleteQuest()
            endif
        else
            if !gfQ.IsRunning()
                gfQ.Start()
            endif
            if gfQ.GetStage() < 10
                gfQ.SetStage(10)
            endif
            V13SideQuestTardisScript gfS = gfQ as V13SideQuestTardisScript
            if gfS != None
                gfS.SetupTardisListeners()
            endif
        endif
    endif
    Quest bmQ = Game.GetFormFromFile(0x0001C000, "Vault13Chronicles.esp") as Quest
    if bmQ != None
        if bmQ.IsCompleted() || bmQ.GetStage() >= 30 || bmQ.IsStageDone(30)
            if !bmQ.IsCompleted()
                bmQ.CompleteAllObjectives()
                bmQ.CompleteQuest()
            endif
        else
            if !bmQ.IsRunning()
                bmQ.Start()
            endif
            if bmQ.GetStage() < 10
                bmQ.SetStage(10)
            endif
            V13SideQuestTardisScript bmS = bmQ as V13SideQuestTardisScript
            if bmS != None
                bmS.SetupTardisListeners()
            endif
        endif
    endif
    Quest pcQ = Game.GetFormFromFile(0x0001D000, "Vault13Chronicles.esp") as Quest
    if pcQ != None
        if pcQ.IsCompleted() || pcQ.GetStage() >= 30 || pcQ.IsStageDone(30)
            if !pcQ.IsCompleted()
                pcQ.CompleteAllObjectives()
                pcQ.CompleteQuest()
            endif
        else
            if !pcQ.IsRunning()
                pcQ.Start()
            endif
            if pcQ.GetStage() < 10
                pcQ.SetStage(10)
            endif
            V13SideQuestTardisScript pcS = pcQ as V13SideQuestTardisScript
            if pcS != None
                pcS.SetupTardisListeners()
            endif
        endif
    endif
    Quest tandiQ = Game.GetFormFromFile(0x00018000, "Vault13Chronicles.esp") as Quest
    if tandiQ != None
        if tandiQ.IsCompleted() || tandiQ.GetStage() >= 40 || tandiQ.IsStageDone(40)
            if !tandiQ.IsCompleted()
                tandiQ.CompleteAllObjectives()
                tandiQ.CompleteQuest()
            endif
        else
            if !tandiQ.IsRunning()
                tandiQ.Start()
            endif
            V13SideQuestTandiRescueScript tandiS = tandiQ as V13SideQuestTandiRescueScript
            if tandiS != None
                tandiS.SetupTandiRescueListeners()
            endif
        endif
    endif
    Quest glowQ = Game.GetFormFromFile(0x00013000, "Vault13Chronicles.esp") as Quest
    if glowQ != None
        if glowQ.IsCompleted() || glowQ.GetStage() >= 40 || glowQ.IsStageDone(40)
            if !glowQ.IsCompleted()
                glowQ.CompleteAllObjectives()
                glowQ.CompleteQuest()
            endif
        elseif !glowQ.IsRunning()
            glowQ.Start()
            V13SideQuestGlowScript glowS = glowQ as V13SideQuestGlowScript
            if glowS != None
                glowS.SetupGlowListeners()
            endif
        endif
    endif
    Quest lhPAQ = Game.GetFormFromFile(0x000D1000, "Vault13Chronicles.esp") as Quest
    if lhPAQ != None
        if lhPAQ.IsCompleted() || lhPAQ.GetStage() >= 40 || lhPAQ.IsStageDone(40)
            if !lhPAQ.IsCompleted()
                lhPAQ.CompleteAllObjectives()
                lhPAQ.CompleteQuest()
            endif
        elseif !lhPAQ.IsRunning()
            lhPAQ.Start()
        endif
        V13SideQuestLostHillsPAScript lhPAS = lhPAQ as V13SideQuestLostHillsPAScript
        if lhPAS != None
            lhPAS.SetupLostHillsPAListeners()
        endif
    endif
EndFunction

bool Function IsPointInShadySandsSafeZone(float ax, float ay)
    return (ax >= 3300.0 && ax <= 9600.0 && ay >= 21100.0 && ay <= 25900.0)
EndFunction

Function DriveSingleCreatureAI(Actor akActor, bool abIsNorthernLair = false)
    if akActor == None || akActor.IsDead() || akActor.IsDisabled()
        return
    endif
    akActor.EnableAI(True)
    V13WastelandCreatureAIScript cAI = (akActor as ObjectReference) as V13WastelandCreatureAIScript
    if cAI != None
        cAI.InitCreatureAI()
    endif
    if !akActor.Is3DLoaded()
        return
    endif
    if akActor.GetWorldSpace() == None
        return
    endif
    Actor kPlayer = Game.GetPlayer()
    if kPlayer == None
        return
    endif
    float px = kPlayer.GetPositionX()
    float py = kPlayer.GetPositionY()
    bool playerInShadySands = IsPointInShadySandsSafeZone(px, py)
    float fDist = akActor.GetDistance(kPlayer)

    ; While the player is inside the Shady Sands Walled Safe Zone, nearby exterior creatures stand down without teleporting
    if playerInShadySands && fDist < 1600.0
        if akActor.IsInCombat() || akActor.GetValue(Game.GetAggressionAV()) > 0.0
            akActor.SetValue(Game.GetAggressionAV(), 0.0)
            akActor.StopCombat()
            akActor.StopCombatAlarm()
        endif
        return
    endif

    akActor.SetValue(Game.GetAggressionAV(), 2.0)
    akActor.SetValue(Game.GetConfidenceAV(), 4.0)

    if fDist > 4200.0
        if akActor.IsInCombat()
            akActor.StopCombat()
        endif
        return
    endif

    if abIsNorthernLair && py < 30000.0 && fDist > 1100.0
        if akActor.IsInCombat()
            akActor.StopCombat()
        endif
        return
    endif

    if fDist < 1350.0
        if !akActor.IsDead() && !kPlayer.IsDead() && !akActor.IsInCombat()
            akActor.StartCombat(kPlayer)
        endif
    endif
EndFunction

Function UpdateExteriorWastelandCreatures()
    Actor kPlayer = Game.GetPlayer()
    if kPlayer != None && IsPointInShadySandsSafeZone(kPlayer.GetPositionX(), kPlayer.GetPositionY())
        kPlayer.StopCombatAlarm()
    endif
    ObjectReference nestRef = Game.GetFormFromFile(0x000035A9, "Vault13Chronicles.esp") as ObjectReference
    if nestRef != None && (nestRef.GetPositionX() < 15500.0 || nestRef.GetPositionY() < 34000.0)
        nestRef.SetPosition(16000.0, 34500.0, -2000.0)
    endif
    int idx = 0
    while idx < 28
        Actor extC = Game.GetFormFromFile(0x00003580 + idx, "Vault13Chronicles.esp") as Actor
        if extC != None
            DriveSingleCreatureAI(extC, false)
        endif
        idx += 1
    endwhile
    int sIdx = 0
    while sIdx < 3
        Actor scorpC = Game.GetFormFromFile(0x000035A6 + sIdx, "Vault13Chronicles.esp") as Actor
        if scorpC != None
            DriveSingleCreatureAI(scorpC, true)
        endif
        sIdx += 1
    endwhile
    Actor hubDclaw = Game.GetFormFromFile(0x000035EA, "Vault13Chronicles.esp") as Actor
    if hubDclaw != None
        DriveSingleCreatureAI(hubDclaw, false)
    endif
    Actor boneyardMother = Game.GetFormFromFile(0x000035D7, "Vault13Chronicles.esp") as Actor
    if boneyardMother != None
        DriveSingleCreatureAI(boneyardMother, false)
    endif
EndFunction

Function SyncWorldMap2161()
    Actor player = Game.GetPlayer()
    if player == None
        return
    endif
    WorldSpace v13World = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if v13World != None && player.GetWorldSpace() == v13World
        if !worldMap2161Synced
            worldMap2161Synced = true
            UpdateSouthernCaliforniaMapMarkers()
            Debug.Notification("[Pip-Boy 2000] Mapa del Sur de California (2161) activo. Viaje rápido habilitado entre localizaciones visitadas.")
        endif
        return
    endif
    if IsPlayerInAny2161Cell()
        if !worldMap2161Synced
            worldMap2161Synced = true
            UpdateSouthernCaliforniaMapMarkers()
        endif
    else
        if worldMap2161Synced
            worldMap2161Synced = false
        endif
    endif
EndFunction

Event Actor.OnLocationChange(Actor akSender, Location akOldLoc, Location akNewLoc)
    BindRadioQuestActive()
    EnsureExplorerEdCorpseDead()
    ForceAllAct1Aliases()
    californiaCoordsSyncedOnce = false
    SyncAllCaliforniaPersistentCoords()
    RefreshV11VisitedFurniture()
    UpdateSouthernCaliforniaMapMarkers()
    int stg = Self.GetStage()
    if Self.IsCompleted() || Self.IsStageDone(40) || hydroCoreAnalyzedInTerm || rewardsGiven
        stg = 40
    endif
    if stg >= 20 && stg < 30
        ApplyV13Act1Stage(stg)
    endif
    StartTimer(0.35, 1)
EndEvent

Event Terminal.OnMenuItemRun(Terminal akSender, int auiMenuItemID, ObjectReference akTerminalRef)
    Terminal mnemoTermBase = Game.GetFormFromFile(0x00001130, "Vault13Chronicles.esp") as Terminal
    Terminal overseerTermBase = Game.GetFormFromFile(0x00001131, "Vault13Chronicles.esp") as Terminal
    Terminal v15BarracksTermBase = Game.GetFormFromFile(0x0000113C, "Vault13Chronicles.esp") as Terminal
    Terminal v15EngTermBase = Game.GetFormFromFile(0x0000113D, "Vault13Chronicles.esp") as Terminal
    if akSender == v15BarracksTermBase && auiMenuItemID == 1
        UnlockVault15Armory()
    elseif akSender == v15EngTermBase && auiMenuItemID == 3
        UnlockVault15CommandCenter()
    elseif akSender == overseerTermBase && auiMenuItemID == 3
        AnalyzeHydroCoreInOverseerTerminal()
    elseif akSender == overseerTermBase && auiMenuItemID == 5
        ReturnPlayerToCommonwealthFromTerminal()
    elseif (akSender == mnemoTermBase || akSender == None) && auiMenuItemID == 4
        ActivateTemporalPortal()
    elseif (akSender == mnemoTermBase || akSender == overseerTermBase || akSender == None) && (auiMenuItemID == 25 || auiMenuItemID == 26)
        Quest qInvCfg = Game.GetFormFromFile(0x000D5000, "Vault13Chronicles.esp") as Quest
        if qInvCfg != None && !qInvCfg.IsRunning()
            qInvCfg.Start()
        endif
        V13MutantInvasionScript invCfgS = qInvCfg as V13MutantInvasionScript
        if invCfgS != None
            invCfgS.SetStrict1997InvasionMode(auiMenuItemID == 26)
        endif
    elseif (akSender == mnemoTermBase || akSender == None) && auiMenuItemID >= 5 && auiMenuItemID <= 11
        V13Act2QuestScript act2Jump = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as V13Act2QuestScript
        if act2Jump != None
            act2Jump.QueueMnemosyneCheckpointJump(auiMenuItemID)
        endif
    elseif (akSender == mnemoTermBase || akSender == None) && auiMenuItemID == 12
        Quest qSide = Game.GetFormFromFile(0x00009500, "Vault13Chronicles.esp") as Quest
        V13SideQuestShadySandsScript sideS = qSide as V13SideQuestShadySandsScript
        if sideS != None
            sideS.QueueJumpToShadySands()
        endif
    elseif (akSender == mnemoTermBase || akSender == None) && auiMenuItemID == 24
        Quest q5Jump = Game.GetFormFromFile(0x00008000, "Vault13Chronicles.esp") as Quest
        V13Act5QuestScript act5Jump = q5Jump as V13Act5QuestScript
        if act5Jump != None
            act5Jump.QueueJumpToCathedral()
        endif
    endif
EndEvent

Function SilentCompleteAct1ForJump()
    introShown = true
    suitGiven = true
    rewardsGiven = true
    hydroCoreAnalyzedInTerm = true
    portalMenuClicked = true
    portalActivated = true
    bunkerVisited = true
    visitedV13 = true
    visitedShadyPass = true
    visitedV15 = true
    if !Self.IsRunning()
        Self.Start()
    endif
    Self.SetObjectiveDisplayed(15, false, false)
    Self.SetObjectiveDisplayed(16, false, false)
    Self.SetObjectiveDisplayed(20, false, false)
    Self.SetObjectiveDisplayed(21, false, false)
    Self.SetObjectiveDisplayed(30, false, false)
    Self.SetObjectiveDisplayed(35, false, false)
    Self.SetObjectiveDisplayed(38, false, false)
    Self.CompleteAllObjectives()
    Self.CompleteQuest()
EndFunction

Function EnsureV13MedicVendorReady(Actor akMedic)
    if akMedic == None
        return
    endif
    Faction vFact = Game.GetFormFromFile(0x00001C56, "Vault13Chronicles.esp") as Faction
    if vFact != None && !akMedic.IsInFaction(vFact)
        akMedic.AddToFaction(vFact)
    endif
    ObjectReference vChest = Game.GetFormFromFile(0x0000219A, "Vault13Chronicles.esp") as ObjectReference
    Form caps = Game.GetFormFromFile(0x0000000F, "Fallout4.esm")
    if vChest != None
        if vChest.IsDisabled()
            vChest.EnableNoWait()
        endif
        if caps != None && vChest.GetItemCount(caps) < 400
            vChest.AddItem(caps, 1200, True)
            Form stim = Game.GetFormFromFile(0x00023736, "Fallout4.esm")
            Form radaway = Game.GetFormFromFile(0x00023742, "Fallout4.esm")
            Form radx = Game.GetFormFromFile(0x00024057, "Fallout4.esm")
            Form water = Game.GetFormFromFile(0x000366C0, "Fallout4.esm")
            Form medx = Game.GetFormFromFile(0x00033779, "Fallout4.esm")
            Form mentats = Game.GetFormFromFile(0x0003377B, "Fallout4.esm")
            Form buffout = Game.GetFormFromFile(0x00033778, "Fallout4.esm")
            Form a10 = Game.GetFormFromFile(0x0001F276, "Fallout4.esm")
            Form bpin = Game.GetFormFromFile(0x0000000A, "Fallout4.esm")
            if stim != None && vChest.GetItemCount(stim) < 8
                vChest.AddItem(stim, 20, True)
            endif
            if radaway != None && vChest.GetItemCount(radaway) < 6
                vChest.AddItem(radaway, 16, True)
            endif
            if radx != None && vChest.GetItemCount(radx) < 6
                vChest.AddItem(radx, 16, True)
            endif
            if water != None && vChest.GetItemCount(water) < 6
                vChest.AddItem(water, 18, True)
            endif
            if medx != None && vChest.GetItemCount(medx) < 4
                vChest.AddItem(medx, 8, True)
            endif
            if mentats != None && vChest.GetItemCount(mentats) < 4
                vChest.AddItem(mentats, 8, True)
            endif
            if buffout != None && vChest.GetItemCount(buffout) < 4
                vChest.AddItem(buffout, 8, True)
            endif
            if a10 != None && vChest.GetItemCount(a10) < 30
                vChest.AddItem(a10, 80, True)
            endif
            if bpin != None && vChest.GetItemCount(bpin) < 8
                vChest.AddItem(bpin, 20, True)
            endif
        endif
    endif
EndFunction

Function OpenV13MedicBarter(Actor akMedic)
    if akMedic == None || akMedic.IsDead()
        return
    endif
    EnsureV13MedicVendorReady(akMedic)
    Utility.Wait(0.15)
    akMedic.ShowBarterMenu()
EndFunction

Event OnHit(ObjectReference akTarget, ObjectReference akAggressor, Form akSource, Projectile akProjectile, bool abPowerAttack, bool abSneakAttack, bool abBashAttack, bool abHitBlocked, string asMaterialName)
    if akTarget != None
        RegisterForHitEvent(akTarget)
    endif
    if bVault15KhansHostile || akTarget == None || akAggressor == None
        return
    endif
    Actor player = Game.GetPlayer()
    Actor aggActor = akAggressor as Actor
    bool isPlayerSide = (player != None && akAggressor == (player as ObjectReference)) || (aggActor != None && aggActor.IsPlayerTeammate())
    if !isPlayerSide
        return
    endif
    int kHitIdx = 0
    while kHitIdx < 12
        int kHitFid = 0x0000254E + kHitIdx
        if kHitFid != 0x00002551 && akTarget == Game.GetFormFromFile(kHitFid, "Vault13Chronicles.esp")
            TriggerVault15KhansHostile()
            return
        endif
        kHitIdx += 1
    endwhile
EndEvent

Event ObjectReference.OnActivate(ObjectReference akSender, ObjectReference akActionRef)
    Actor player = Game.GetPlayer()
    if akSender == None || akActionRef != player
        return
    endif
    ObjectReference jacActRef = Game.GetFormFromFile(0x00002110, "Vault13Chronicles.esp") as ObjectReference
    if jacActRef != None && akSender == jacActRef
        UnstickOrphanedJacorenScenes()
        if Self.GetStage() == 30 && hydroCoreAnalyzedInTerm
            Self.SetStage(40)
            ApplyV13Act1Stage(40)
        endif
        return
    endif
    int rIdx = 0
    while rIdx < 8
        Actor rAct = Game.GetFormFromFile(0x00002150 + rIdx, "Vault13Chronicles.esp") as Actor
        if rAct != None && akSender == (rAct as ObjectReference)
            int oIdx = 0
            while oIdx < 8
                if oIdx != rIdx
                    Actor oAct = Game.GetFormFromFile(0x00002150 + oIdx, "Vault13Chronicles.esp") as Actor
                    if oAct != None && oAct.IsTalking()
                        SilenceResidentActor(oAct)
                    endif
                endif
                oIdx += 1
            endwhile
            Quest q2 = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as Quest
            int q2Stg = 0
            if q2 != None
                q2Stg = q2.GetStage()
            endif
            if (rIdx == 3 && q2Stg >= 15 && q2Stg < 20) || q2Stg == 35 || q2Stg == 38 || IsJacorenInDialogueOrScene()
                isPlayingLongMonologue = false
                isPlayingShortHelo = false
                longMonologueResidentIdx = -1
                return
            endif
            if rIdx == 4
                Message medicMsg = Game.GetFormFromFile(0x00001C76, "Vault13Chronicles.esp") as Message
                if medicMsg != None
                    int mChoice = medicMsg.Show()
                    if mChoice == 0
                        OpenV13MedicBarter(rAct)
                        return
                    elseif mChoice == 2
                        return
                    endif
                endif
            endif
            lastSpokenResidentIdx = rIdx
            playerStoppedTicks = 10
            if isPlayingShortHelo && rAct.IsTalking() && longMonologueResidentIdx != rIdx
                PlayResidentFullMonologue(rAct, rIdx)
            elseif rAct.IsTalking()
                longMonologueResidentIdx = rIdx
                isPlayingLongMonologue = true
                isPlayingShortHelo = false
            else
                pendingActivateResidentIdx = rIdx
                StartTimer(0.35, 4)
            endif
            return
        endif
        rIdx += 1
    endwhile
EndEvent

Event Scene.OnEnd(Scene akSender)
    Scene act1IntroSc = Game.GetFormFromFile(0x00004100, "Vault13Chronicles.esp") as Scene
    Scene act1RetSc = Game.GetFormFromFile(0x00004101, "Vault13Chronicles.esp") as Scene
    if act1IntroSc != None && akSender == act1IntroSc
        if Self.GetStage() >= 15 && Self.GetStage() < 20
            Self.SetStage(20)
            ApplyV13Act1Stage(20)
        endif
    elseif act1RetSc != None && akSender == act1RetSc
        if Self.GetStage() >= 30 || hydroCoreAnalyzedInTerm
            if Self.GetStage() < 40
                Self.SetStage(40)
            endif
            ApplyV13Act1Stage(40)
            StartTimer(0.35, 8)
        endif
    endif
EndEvent

Event OnStageSet(int auiStageID, int auiItemID)
    if auiStageID == 22 || auiStageID == 23
        if !bVault15KhansTruce && !bVault15KhansHostile
            bVault15KhansTruce = true
            UnlockAndOpenVault15BarracksDoors()
            UnlockVault15Armory()
            UnlockVault15CommandCenter()
            if auiStageID == 22
                Debug.Notification("[Desafío Khan] Garl respeta tu fuerza y ordena a los Khans abrir paso hacia los niveles inferiores del Refugio 15.")
            else
                Debug.Notification("[Parlamento Khan] Has convencido a Garl: los Khans te permiten registrar el archivo del Refugio 15 en paz.")
            endif
        endif
    elseif auiStageID == 24
        if !bVault15KhansHostile
            StartTimer(0.25, 6)
        endif
    endif
    ApplyV13Act1Stage(auiStageID)
    StartTimer(0.2, 1)
EndEvent

Event OnTimer(int aiTimerID)
    if aiTimerID == 1
        CheckProgressionAndLevelGate()
        Actor player = Game.GetPlayer()
        Cell mnemoCell = Game.GetFormFromFile(0x00002000, "Vault13Chronicles.esp") as Cell
        Cell v13Cell = Game.GetFormFromFile(0x00002100, "Vault13Chronicles.esp") as Cell
        Cell caveCell = Game.GetFormFromFile(0x00002200, "Vault13Chronicles.esp") as Cell
        Cell v15Cell = Game.GetFormFromFile(0x00002500, "Vault13Chronicles.esp") as Cell
        WorldSpace v13World = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
        Cell pCell = None
        if player != None
            pCell = player.GetParentCell()
        endif
        bool inMnemo = (pCell != None && mnemoCell != None && pCell == mnemoCell)
        bool inV13 = (pCell != None && ((v13Cell != None && pCell == v13Cell) || (caveCell != None && pCell == caveCell)))
        bool inV15 = (pCell != None && v15Cell != None && pCell == v15Cell)
        bool inCaliWorld = (player != None && v13World != None && player.GetWorldSpace() == v13World)
        if pCell != None && v13Cell != None && pCell == v13Cell && !residentTimerActive
            residentTimerActive = true
            StartTimer(0.6, 3)
        endif
        if inMnemo || inV13 || inV15 || inCaliWorld
            Quest junktownQ1 = Game.GetFormFromFile(0x00010000, "Vault13Chronicles.esp") as Quest
            V13SideQuestJunktownScript junktownS1 = junktownQ1 as V13SideQuestJunktownScript
            if junktownS1 != None
                junktownS1.CheckDogmeatProximity()
            endif
        endif
        CheckSettlementQuestProximity(player, inCaliWorld, pCell)
        if inCaliWorld && player != None
            float bpx = player.GetPositionX()
            float bpy = player.GetPositionY()
            if Math.Abs(bpx) > 39800.0 || Math.Abs(bpy) > 39800.0
                float bnx = bpx
                float bny = bpy
                if bnx < -39800.0
                    bnx = -38800.0
                elseif bnx > 39800.0
                    bnx = 38800.0
                endif
                if bny < -39800.0
                    bny = -38800.0
                elseif bny > 39800.0
                    bny = 38800.0
                endif
                float bnz = player.GetPositionZ()
                float bgz = EvalCaliforniaGroundZ(bnx, bny)
                if bnz < bgz + 12.0
                    bnz = bgz + 12.0
                endif
                player.SetPosition(bnx, bny, bnz)
                Debug.Notification("[Frontera de California] No puedes seguir por ahí.")
            endif
        endif
        if inMnemo || inV13 || inV15 || inCaliWorld || Self.GetStage() < 15 || !introShown
            StartTimer(2.0, 1)
        endif
    elseif aiTimerID == 2
        AdvanceHydroCoreWalkStep()
    elseif aiTimerID == 3
        Actor player = Game.GetPlayer()
        Cell v13Cell = Game.GetFormFromFile(0x00002100, "Vault13Chronicles.esp") as Cell
        if player != None && v13Cell != None && player.GetParentCell() == v13Cell
            UpdateVault13ResidentMonologues()
            StartTimer(0.6, 3)
        else
            residentTimerActive = false
            lastSpokenResidentIdx = -1
            longMonologueResidentIdx = -1
            playerStoppedTicks = 0
            isPlayingLongMonologue = false
            isPlayingShortHelo = false
            silencedResidentIdx = -1
        endif
    elseif aiTimerID == 4
        if pendingActivateResidentIdx >= 0 && pendingActivateResidentIdx < 8
            int actIdx = pendingActivateResidentIdx
            pendingActivateResidentIdx = -1
            Actor rAct = Game.GetFormFromFile(0x00002150 + actIdx, "Vault13Chronicles.esp") as Actor
            if rAct != None && !IsJacorenInDialogueOrScene()
                if rAct.IsTalking()
                    lastSpokenResidentIdx = actIdx
                    longMonologueResidentIdx = actIdx
                    isPlayingLongMonologue = true
                    isPlayingShortHelo = false
                    playerStoppedTicks = 10
                else
                    PlayResidentFullMonologue(rAct, actIdx)
                endif
            endif
        endif
    elseif aiTimerID == 5
        if Utility.IsInMenuMode()
            StartTimer(0.35, 5)
            return
        endif
        bMenuReturnBusy = false
        Actor player5 = Game.GetPlayer()
        ObjectReference mnemoDest = Game.GetFormFromFile(0x00002002, "Vault13Chronicles.esp") as ObjectReference
        if player5 != None && mnemoDest != None
            worldMap2161Synced = false
            player5.MoveTo(mnemoDest, 0.0, 0.0, 0.0, true)
            Quest junktownQ5 = Game.GetFormFromFile(0x00010000, "Vault13Chronicles.esp") as Quest
            if junktownQ5 != None
                V13SideQuestJunktownScript junktownS5 = junktownQ5 as V13SideQuestJunktownScript
                if junktownS5 != None
                    junktownS5.SyncDogmeatWithPlayer()
                endif
            endif
            Debug.Notification("[Archivo Mnemosyne - 2287] Has regresado a la Commonwealth. Tu progreso en 2161 se conserva intacto para cuando vuelvas.")
        endif
    elseif aiTimerID == 6
        Scene garlStopT = Game.GetFormFromFile(0x000D7100, "Vault13Chronicles.esp") as Scene
        if garlStopT != None && garlStopT.IsPlaying()
            garlStopT.Stop()
        endif
        TriggerVault15KhansHostile()
    elseif aiTimerID == 7
        if !IsJacorenInDialogueOrScene()
            if IsPlayerInMnemosyneCell()
                if !exteriorInitialized
                    EnableMnemosyneAndVault13()
                endif
                SyncVault13ExpeditionDoors()
            else
                SyncAllCaliforniaPersistentCoords()
                EnableMnemosyneAndVault13()
                Actor p7 = Game.GetPlayer()
                Cell v15C7 = Game.GetFormFromFile(0x00002500, "Vault13Chronicles.esp") as Cell
                int stg7 = Self.GetStage()
                if Self.IsCompleted() || Self.IsStageDone(40) || hydroCoreAnalyzedInTerm || rewardsGiven
                    stg7 = 40
                endif
                if stg7 >= 20 && p7 != None && v15C7 != None && p7.GetParentCell() == v15C7
                    SetVault15State(true)
                endif
            endif
        endif
    elseif aiTimerID == 8
        Actor jac8 = Game.GetFormFromFile(0x00002110, "Vault13Chronicles.esp") as Actor
        Actor p8 = Game.GetPlayer()
        if Utility.IsInMenuMode() || (jac8 != None && (jac8.IsTalking() || jac8.IsInDialogueWithPlayer()))
            StartTimer(0.5, 8)
            return
        endif
        Quest act2Q8 = Game.GetFormFromFile(0x00005000, "Vault13Chronicles.esp") as Quest
        if act2Q8 != None && !act2Q8.IsCompleted() && act2Q8.GetStage() < 18
            if !act2Q8.IsRunning()
                act2Q8.Start()
            endif
            if act2Q8.GetStage() < 15
                act2Q8.SetStage(15)
            endif
            Scene act2Intro8 = Game.GetFormFromFile(0x00005100, "Vault13Chronicles.esp") as Scene
            if p8 != None && jac8 != None && jac8.GetDistance(p8) <= 340.0 && act2Intro8 != None && !act2Intro8.IsPlaying()
                V13Act2QuestScript act2S8 = act2Q8 as V13Act2QuestScript
                if act2S8 != None
                    act2S8.ForceAllAct2Aliases()
                endif
                act2Intro8.Start()
            else
                act2Q8.SetStage(18)
            endif
        endif
    endif
EndEvent

Function TriggerSettlementProximityStage(int aiQuestFormID, int aiStageID)
    Quest q = Game.GetFormFromFile(aiQuestFormID, "Vault13Chronicles.esp") as Quest
    if q != None && !q.IsCompleted() && !q.IsStageDone(40) && !q.IsStageDone(aiStageID) && q.GetStage() < aiStageID
        if !q.IsRunning()
            q.Start()
        endif
        q.SetStage(aiStageID)
    endif
EndFunction

Function CheckSettlementQuestProximity(Actor player, bool inCaliWorld, Cell pCell)
    if player == None
        return
    endif
    Cell lhCell = Game.GetFormFromFile(0x00002B00, "Vault13Chronicles.esp") as Cell
    if pCell != None && lhCell != None && pCell == lhCell
        TriggerSettlementProximityStage(0x000D1000, 11)
        TriggerSettlementProximityStage(0x00013000, 11)
        return
    endif
    Cell wtCell = Game.GetFormFromFile(0x00002800, "Vault13Chronicles.esp") as Cell
    if pCell != None && wtCell != None && pCell == wtCell
        TriggerSettlementProximityStage(0x00013000, 22)
        return
    endif
    if !inCaliWorld
        return
    endif

    float px = player.GetPositionX()
    float py = player.GetPositionY()
    float dx = 0.0
    float dy = 0.0

    ; Shady Sands (6500, 23500) r=4500 -> 0x00009500 Stg 11 + Tandi (0x00018000) Stg 15 si ya se completó Shady Sands
    dx = px - 6500.0
    dy = py - 23500.0
    if dx * dx + dy * dy <= 20250000.0
        TriggerSettlementProximityStage(0x00009500, 11)
        Quest qShady = Game.GetFormFromFile(0x00009500, "Vault13Chronicles.esp") as Quest
        if qShady != None && (qShady.IsCompleted() || qShady.GetStage() >= 40 || qShady.IsStageDone(40))
            Actor aradeshProx = Game.GetFormFromFile(0x000035A0, "Vault13Chronicles.esp") as Actor
            Actor tandiProx = Game.GetFormFromFile(0x000035A1, "Vault13Chronicles.esp") as Actor
            if (aradeshProx == None || (!aradeshProx.IsTalking() && !aradeshProx.IsInDialogueWithPlayer() && player.GetDistance(aradeshProx) >= 2200.0)) && (tandiProx == None || player.GetDistance(tandiProx) >= 2000.0)
                TriggerSettlementProximityStage(0x00018000, 15)
            endif
        endif
    endif

    ; Junktown (7500, 5500) r=4500 -> 0x00010000 Stg 11 (Killian y Lars) + 0x00019000 Stg 15 (Neal)
    dx = px - 7500.0
    dy = py - 5500.0
    if dx * dx + dy * dy <= 20250000.0
        TriggerSettlementProximityStage(0x00010000, 11)
        TriggerSettlementProximityStage(0x00019000, 15)
    endif

    ; The Hub (-3500, -13500) r=5200 -> 0x00011000 Stg 11 (Irwin) + 0x0001A000 Stg 15 (Justin Greene) + 0x0001E000 Stg 15 (Martha Rastello)
    dx = px + 3500.0
    dy = py + 13500.0
    if dx * dx + dy * dy <= 27040000.0
        TriggerSettlementProximityStage(0x00011000, 11)
        TriggerSettlementProximityStage(0x0001A000, 15)
        TriggerSettlementProximityStage(0x0001E000, 15)
    endif

    ; Old Town Lorenzo Shack (2540, -13500) r=480 -> Confrontation + Stage 20
    dx = px - 2540.0
    dy = py + 13500.0
    if dx * dx + dy * dy <= 230400.0
        V13SideQuestLostHillsPAScript lhPAS = Game.GetFormFromFile(0x000D1000, "Vault13Chronicles.esp") as V13SideQuestLostHillsPAScript
        if lhPAS != None
            lhPAS.NotifyPlayerApproachedOldTownShack()
        endif
    endif

    ; Paso Norte / Khans (21500, 18500) r=4000 -> 0x00012000 Stg 11 (Diana)
    dx = px - 21500.0
    dy = py - 18500.0
    if dx * dx + dy * dy <= 16000000.0
        TriggerSettlementProximityStage(0x00012000, 11)
    endif

    ; Lost Hills Exterior (-24500, -7500) r=4200 -> 0x00013000 Stg 11 (Cabbot)
    dx = px + 24500.0
    dy = py + 7500.0
    if dx * dx + dy * dy <= 17640000.0
        TriggerSettlementProximityStage(0x00013000, 11)
    endif

    ; El Resplandor / Escotilla de West Tek (31500, -33850) r=4200 -> 0x00013000 Stg 20
    dx = px - 31500.0
    dy = py + 33850.0
    if dx * dx + dy * dy <= 17640000.0
        TriggerSettlementProximityStage(0x00013000, 20)
    endif

    ; Boneyard / Adytum (7 distritos): triggers independientes por distrito (r=2400)
    dx = px + 6800.0
    dy = py + 33180.0
    if dx * dx + dy * dy <= 5760000.0
        TriggerSettlementProximityStage(0x00014000, 11)
    endif
    dx = px - 2200.0
    dy = py + 31600.0
    if dx * dx + dy * dy <= 5760000.0
        TriggerSettlementProximityStage(0x000D2000, 11)
    endif
    dx = px + 7800.0
    dy = py + 30850.0
    if dx * dx + dy * dy <= 5760000.0
        TriggerSettlementProximityStage(0x000D3000, 11)
    endif
    dx = px + 2200.0
    dy = py + 34400.0
    if dx * dx + dy * dy <= 5760000.0
        TriggerSettlementProximityStage(0x000D4000, 11)
    endif
EndFunction

Function RefreshV11VisitedFurniture()
    Actor player = Game.GetPlayer()
    WorldSpace v13World = Game.GetFormFromFile(0x00003400, "Vault13Chronicles.esp") as WorldSpace
    if player == None || v13World == None || player.GetWorldSpace() != v13World
        return
    endif
    ObjectReference subCab = Game.GetFormFromFile(0x00113374, "Vault13Chronicles.esp") as ObjectReference
    if subCab != None && subCab.Is3DLoaded()
        if Math.Abs(subCab.GetAngleZ() - 270.0) > 5.0 || Math.Abs(subCab.GetPositionX() - 23788.0) > 5.0
            subCab.SetPosition(23788.0, -23095.0, 308.0)
            subCab.SetAngle(0.0, 0.0, 270.0)
        endif
    endif
    Form cabBase = Game.GetFormFromFile(0x00049DA0, "Fallout4.esm")
    Form rrBase = Game.GetFormFromFile(0x000F397A, "Fallout4.esm")
    if cabBase != None && rrBase != None
        ObjectReference cabRef = Game.FindClosestReferenceOfType(cabBase, player.GetPositionX(), player.GetPositionY(), player.GetPositionZ(), 1600.0)
        if cabRef != None && cabRef.Is3DLoaded() && (Math.Abs(cabRef.GetAngleX()) > 5.0 || Math.Abs(cabRef.GetAngleY()) > 5.0)
            ObjectReference rrRef = Game.FindClosestReferenceOfType(rrBase, cabRef.GetPositionX(), cabRef.GetPositionY(), cabRef.GetPositionZ(), 800.0)
            if rrRef != None && rrRef.Is3DLoaded()
                float angZ = rrRef.GetAngleZ()
                float c = Math.Cos(angZ)
                float s = Math.Sin(angZ)
                cabRef.SetPosition(rrRef.GetPositionX() - 315.0 * c + 148.0 * s, rrRef.GetPositionY() + 315.0 * s + 148.0 * c, rrRef.GetPositionZ())
                cabRef.SetAngle(0.0, 0.0, angZ)
            endif
        endif
    endif
EndFunction
