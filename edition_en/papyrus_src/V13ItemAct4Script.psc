Scriptname V13ItemAct4Script extends ObjectReference

Event OnContainerChanged(ObjectReference akNewContainer, ObjectReference akOldContainer)
    if akNewContainer == Game.GetPlayer()
        Quest q = Game.GetFormFromFile(0x00007000, "Vault13Chronicles.esp") as Quest
        if q != None && q.GetStage() >= 15 && q.GetStage() < 29
            V13Act4QuestScript act4S = q as V13Act4QuestScript
            if act4S != None
                act4S.ForceAllAct4Aliases()
            endif
        endif
    endif
EndEvent
