

                    MEMBER
    INCLUDE('Keycodes.clw')
    INCLUDE('Equates.clw')
    INCLUDE('AutoComplete.inc'),ONCE


                    MAP
                        MODULE('AutoComplete.CLW')
CompareStrings              PROCEDURE(STRING LeftString, STRING RightString),BOOL
                        END
                    END

CompareStrings      PROCEDURE(STRING LeftString, STRING RightString)
ReturnValue             BOOL
Characters              LONG
    CODE
        ReturnValue = FALSE
        
        LOOP
            IF LEN(LeftString) <> LEN(RightString) THEN BREAK.
            
            IF LeftString <> RightString THEN BREAK.
            
            ReturnValue = TRUE
            
            BREAK
        END
        
        RETURN(ReturnValue)
        

AutoComplete.Construct  PROCEDURE()
    CODE
        
AutoComplete.Destruct   PROCEDURE()
    CODE
        IF NOT (SELF.AutoCompleteKeyValue &= NULL)
            DISPOSE(SELF.AutoCompleteKeyValue)
        END
        
        IF NOT (SELF.AutoCompleteKeyPosition &= NULL)
            DISPOSE(SELF.AutoCompleteKeyPosition)
        END
        
AutoComplete.Init       PROCEDURE(LONG Control, *STRING AutoCompleteField, LONG LookupHotkey, LONG ScrollUpKey, LONG ScrollDownKey, LONG PositionKeyLength, *IFileAccess FileAccess)
    CODE
        IF (FileAccess &= NULL)
            MESSAGE('PROGRAMMER ERROR: Interface is null pointer')
        END
            
        IF Control <> 0
            SELF.Control                  = Control
            SELF.Control{PROP:Imm}        = TRUE
            SELF.FileAccess              &= FileAccess
            SELF.AutoCompleteField       &= AutoCompleteField
            SELF.AutoCompleteKeyValue    &= NEW STRING(LEN(AutoCompleteField))
            SELF.AutoCompleteKeyPosition &= NEW STRING(PositionKeyLength)
            SELF.LengthAutoCompleteField  = LEN(SELF.AutoCompleteField)
            SELF.LookupHotkey             = LookupHotkey
            SELF.ScrollUpKey              = ScrollUpKey
            SELF.ScrollDownKey            = ScrollDownKey
            
            if LookupHotKey <> 0
                SELF.Control{PROP:Alrt, 255} = LookupHotKey
            end
            
!            SELF.Control{PROP:Alrt, 255}  = TabKey
            SELF.Control{PROP:Alrt, 255}  = ScrollUpKey
            SELF.Control{PROP:Alrt, 255}  = ScrollDownKey
            
            SELF.Control{PROP:Alrt, 255}  = BSKEY
            SELF.Control{PROP:Alrt, 255}  = LeftKey
            SELF.Control{PROP:Alrt, 255}  = ShiftLeft
            SELF.Control{PROP:Alrt, 255}  = CtrlShiftLeft
            SELF.Control{PROP:Alrt, 255}  = CtrlLeft
            SELF.Control{PROP:Alrt, 255}  = RightKey
            SELF.Control{PROP:Alrt, 255}  = ShiftRight
            SELF.Control{PROP:Alrt, 255}  = CtrlRight
            SELF.Control{PROP:Alrt, 255}  = CtrlShiftRight
            SELF.Control{PROP:Alrt, 255}  = HomeKey
            SELF.Control{PROP:Alrt, 255}  = ShiftHome
            SELF.Control{PROP:Alrt, 255}  = CtrlHome
            SELF.Control{PROP:Alrt, 255}  = EndKey
            SELF.Control{PROP:Alrt, 255}  = ShiftEnd
            SELF.Control{PROP:Alrt, 255}  = CtrlEnd
            SELF.Control{PROP:Alrt, 255}  = DeleteKey
        ELSE
            MESSAGE('Programmer Error: Passed Control Value cannot be zero','AutoComplete.Init()')
        END
        
AutoComplete.TakeEvent  PROCEDURE()
ReturnValue                     BOOL
SelectionStart                  LONG
SelectionEnd                    LONG

    CODE
        
        ReturnValue = FALSE
        
        SelectionStart = SELF.Control{PROP:SelStart}
        SelectionEnd   = SELF.Control{PROP:SelEnd}

        CASE FIELD()
        OF SELF.Control
            CASE EVENT()
            OF EVENT:Selected
                SELF.Control{PROP:SelStart} = 1
                SELF.Control{PROP:SelEnd} = -1

            OF EVENT:NewSelection
                SELF.CursorPosition = SELF.GetCursorPosition(1)
                
                CASE KEYCODE()
                OF BSKEY
                    IF SELF.EntryState = ENTRYSTATE:LookAheadOn
                        SELF.CursorPosition -= 1
                        IF SELF.CursorPosition > 0
                            IF SELF.FileAccess.LookAhead(SUB(SELF.Control{PROP:ScreenText}, 1, SELF.CursorPosition), SELF.AutoCompleteKeyValue, SELF.AutoCompleteKeyPosition)
                                SELF.Control{PROP:ScreenText} = SELF.JoinStrings( SELF.Control{PROP:ScreenText}, SELF.AutoCompleteKeyValue, SELF.CursorPosition)
    
                                SELF.Control{PROP:SelStart}   = SELF.CursorPosition
                                SELF.Control{PROP:SelEnd}     = -1

                            END
                        ELSE
                            SELF.Control{PROP:ScreenText} = ''
                            SELF.Control{PROP:SelStart}   = 1
                        END
                        
                        SELF.Control{PROP:SelEnd}     = -1
                    END
                    
                OF LeftKey
                OROF ShiftLeft
                OROF CtrlShiftLeft
                OROF CtrlLeft
                OROF RightKey
                OROF ShiftRight
                OROF CtrlRight
                OROF CtrlShiftRight
                OROF HomeKey
                OROF ShiftHome
                OROF CtrlHome
                OROF EndKey
                OROF ShiftEnd
                OROF CtrlEnd
                    ! We don't want thesse keys processed by the ELSE
                    
                OF DeleteKey
!                    SELF.Control{PROP:Touched} = FALSE
                    CASE SELF.EntryState
                    OF ENTRYSTATE:LookAheadOn
                        SELF.EntryState = ENTRYSTATE:LookAheadOff

                        ! Truncate control text from cursor position
                        ! TODO: Put into a private function
                        IF SELF.CursorPosition > 0
                            SELF.Control{PROP:ScreenText} = SUB(SELF.Control{PROP:ScreenText}, 1, SELF.CursorPosition)
                            SELF.Control{PROP:SelStart}   = SELF.CursorPosition +1
                        ELSE
                            SELF.Control{PROP:ScreenText} = ''
                            SELF.Control{PROP:SelStart}   = 1
                        END
                        
                        SELF.Control{PROP:SelEnd}     = -1
                    END
                    
                OF MouseLeft
                    SELF.EntryState = ENTRYSTATE:LookAheadOff
                    SELF.CursorPosition = SELF.Control{PROP:SelStart}

                OF SpaceKey
                    SELF.EntryState = ENTRYSTATE:LookAheadOn
                    IF SELF.FileAccess.LookAhead(SUB(SELF.Control{PROP:ScreenText}, 1, SELF.CursorPosition), SELF.AutoCompleteKeyValue, SELF.AutoCompleteKeyPosition)
                        SELF.Control{PROP:ScreenText} = SELF.JoinStrings( SELF.Control{PROP:ScreenText}, SELF.AutoCompleteKeyValue, SELF.CursorPosition)
    
                        SELF.Control{PROP:SelStart}   = SELF.CursorPosition
                        SELF.Control{PROP:SelEnd}     = -1
                    ELSE
                        SELF.EntryState = ENTRYSTATE:LookAheadOff
                    END
                    
                ELSE
                    SELF.EntryState = ENTRYSTATE:LookAheadOn
                    IF SELF.FileAccess.LookAhead(SUB(SELF.Control{PROP:ScreenText}, 1, SELF.CursorPosition), SELF.AutoCompleteKeyValue, SELF.AutoCompleteKeyPosition)
                        SELF.Control{PROP:ScreenText} = SELF.JoinStrings( SELF.Control{PROP:ScreenText}, SELF.AutoCompleteKeyValue, SELF.CursorPosition)
    
                        SELF.Control{PROP:SelStart}   = SELF.CursorPosition
                        SELF.Control{PROP:SelEnd}     = -1
                    END
                END
                
            OF EVENT:PreAlertKey
                CASE KEYCODE()
                OF BSKEY
                    ReturnValue = TRUE
                    
                OF LeftKey
                OROF ShiftLeft
                OROF CtrlShiftLeft
                OROF CtrlLeft
                OROF RightKey
                OROF ShiftRight
                OROF CtrlRight
                OROF CtrlShiftRight
                OROF HomeKey
                OROF ShiftHome
                OROF CtrlHome
                OROF EndKey
                OROF ShiftEnd
                OROF CtrlEnd
                OROF DeleteKey
                    IF SELF.EntryState = ENTRYSTATE:LookAheadOff
                        ReturnValue = TRUE
                    END
                END
                
            OF EVENT:AlertKey
                SELF.CursorPosition = SELF.GetCursorPosition(1)
                
                CASE KEYCODE()
                OF UpKey
                    IF SELF.FileAccess.TakeScrollUp(SELF.AutoCompleteKeyValue, SELF.AutoCompleteKeyPosition)
                        SELF.Control{PROP:ScreenText} = SELF.AutoCompleteKeyValue
                        SELF.Control{PROP:SelStart} = SELF.CursorPosition
                        SELF.Control{PROP:SelEnd} = -1
                        SELF.EntryState = ENTRYSTATE:LookAheadOn
                    END
                    
                OF DownKey
                    IF SELF.FileAccess.TakeScrollDown(SELF.AutoCompleteKeyValue, SELF.AutoCompleteKeyPosition)
                        SELF.Control{PROP:ScreenText} = SELF.AutoCompleteKeyValue
                        SELF.Control{PROP:SelStart} = SELF.CursorPosition
                        SELF.Control{PROP:SelEnd} = -1
                        SELF.EntryState = ENTRYSTATE:LookAheadOn
                    END
                    
                else
                    IF SELF.LookupHotkey <> 0 AND SELF.LookupHotkey = keycode()
                        if SELF.FileAccess.TakeLookup(SUB(SELF.Control{PROP:ScreenText}, 1, SELF.CursorPosition), SELF.AutoCompleteKeyValue, SELF.AutoCompleteKeyPosition)
                            post(event:Accepted, self.Control)
                        end
                    end
                END
                
                CASE SELF.EntryState
                OF ENTRYSTATE:LookAheadOn
                    CASE KEYCODE()
                    OF LeftKey
                    OROF ShiftLeft
                    OROF CtrlShiftLeft
                    OROF CtrlLeft
                    OROF ShiftRight
                    OROF CtrlShiftRight
                    OROF CtrlRight
                        SELF.EntryState = ENTRYSTATE:LookAheadOff
                        SELF.Control{PROP:SelStart}   = SELF.CursorPosition
                        
                    OF BSKey
                        
                    OF DeleteKey
                        SELF.EntryState = ENTRYSTATE:LookAheadOff
                        SELF.Control{PROP:SelStart}   = SELF.CursorPosition
                        SELF.Control{PROP:SelEnd}     = -1
                        FORWARDKEY(SELF.Control)
                        
                    OF RightKey
                        SELF.EntryState = ENTRYSTATE:LookAheadOff
                        SELF.Control{PROP:SelStart}   = -1
                        SELF.CursorPosition           = SELF.Control{PROP:SelStart}
                    OF HomeKey
                    OROF CtrlHome
                        SELF.EntryState = ENTRYSTATE:LookAheadOff
                        SELF.Control{PROP:SelStart} = 1
                        
                    OF EndKey
                    OROF CtrlEnd
                        SELF.EntryState = ENTRYSTATE:LookAheadOff
                        SELF.Control{PROP:SelStart} = -1
                        SELF.CursorPosition         = SELF.Control{PROP:SelStart}
                        
                    END
                END
            END
        END
        
        RETURN(ReturnValue)

AutoComplete.GetValueEntered    PROCEDURE()
    CODE
        IF SELF.CursorPosition = 1
            RETURN('')
        ELSE
            RETURN(SUB(SELF.Control{PROP:ScreenText}, 1, SELF.CursorPosition -1))
        END
        
AutoComplete.JoinStrings        PROCEDURE(STRING ScreenText, STRING LookupText, LONG CursorPos)
    CODE
        RETURN(SUB(ScreenText, 1, CursorPos-1) & SUB(LookupText, CursorPos, LEN(CLIP(LookupText)) -CursorPos +1))
        


AutoComplete.GetCursorPosition  PROCEDURE(LONG InternalYN = 0)
ReturnValue                             LONG
SelectionStart                          LONG
SelectionEnd                            LONG

    CODE
        ReturnValue = 0
        IF InternalYN = 0
            ReturnValue = SELF.CursorPosition
        ELSE
            SelectionStart = SELF.Control{PROP:SelStart}
            SelectionEnd   = SELF.Control{PROP:SelEnd}
            IF SelectionEnd = 0        ! Nothing selected
                ReturnValue = SelectionStart
            ELSE
                ! Depending on how the user makes their selection, SelEnnd can be less than SelStart, Ie. mouse drag from right to left
                ReturnValue = CHOOSE(SelectionStart > SelectionEnd, SelectionEnd, SelectionStart)
            END
            
        END
        
        RETURN(ReturnValue)
        

        