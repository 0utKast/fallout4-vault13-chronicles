Scriptname V13TermMariposaScript extends ObjectReference

bool bMariposaMenuBusy = False

Event OnActivate(ObjectReference akActionRef)
    if bMariposaMenuBusy
        return
    endif
    Actor player = Game.GetPlayer()
    if akActionRef != player || player == None
        return
    endif
    bMariposaMenuBusy = True

    Quest q4 = Game.GetFormFromFile(0x00007000, "Vault13Chronicles.esp") as Quest
    V13Act4QuestScript act4S = q4 as V13Act4QuestScript
    if act4S != None
        act4S.RegisterPlayerEvents()
    endif

    Utility.Wait(0.55)

    if q4 == None || act4S == None || act4S.IsMariposaCountdownActive() || act4S.IsMariposaCollapsed() || q4.GetStage() >= 29
        bMariposaMenuBusy = False
        return
    endif

    if !act4S.CanSabotageMariposaVats()
        bMariposaMenuBusy = False
        act4S.EnforceLieutenantBeforeSabotage()
        return
    endif

    Message vatsMenu = Game.GetFormFromFile(0x00001CA5, "Vault13Chronicles.esp") as Message
    if vatsMenu != None
        int choice = vatsMenu.Show(0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
        if choice >= 0 && choice <= 2
            act4S.HandleMariposaVatsMenuOption(choice)
        endif
    endif
    bMariposaMenuBusy = False
EndEvent
