Scriptname V13ChestAct4Script extends ObjectReference

Event OnActivate(ObjectReference akActionRef)
    Actor player = Game.GetPlayer()
    if akActionRef == player
        Quest q = Game.GetFormFromFile(0x00007000, "Vault13Chronicles.esp") as Quest
        if q != None && q.GetStage() >= 15 && q.GetStage() < 29
            V13Act4QuestScript act4S = q as V13Act4QuestScript
            if act4S != None && !act4S.CanSabotageMariposaVats()
                act4S.EnforceLieutenantBeforeSabotage()
                return
            endif
            if act4S != None
                act4S.GrantMariposaSabotageItems(player)
                act4S.ForceAllAct4Aliases()
            endif
            Debug.Notification("[Lieutenant's Vault] Master Encryption Codes acquired. Use them at the Vats Control Console to destroy Mariposa.")
        endif
    endif
EndEvent
