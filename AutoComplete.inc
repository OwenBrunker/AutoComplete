    OMIT('_EndOfInclude_', _AutoComplete_)
_AutoComplete_  EQUATE(1)

IFileAccess         INTERFACE,TYPE
LookAhead               PROCEDURE(STRING AutoCompleteSegment, *STRING KeyField, *STRING RecordPos),BOOL,PROC,VIRTUAL
TakeLookup              PROCEDURE(STRING AutoCompleteSegment, *STRING KeyField, *STRING RecordPos),BOOL,PROC,VIRTUAL
TakeScrollUp            PROCEDURE(*STRING KeyField, *STRING RecordPos),BOOL,PROC,VIRTUAL
TakeScrollDown          PROCEDURE(*STRING KeyField, *STRING RecordPos),BOOL,PROC,VIRTUAL
IsDuplicatesExist       PROCEDURE(STRING AutoCompleteSegment),BOOL,VIRTUAL
                    END


ENTRYSTATE:LookAheadOff EQUATE(0)
ENTRYSTATE:LookAheadOn  EQUATE(1)

AutoComplete    CLASS,TYPE,MODULE('AutoComplete.clw'),LINK('AutoComplete.clw', _AutoLink_),DLL(_AutoDll_)
Control                 LONG
LookupHotkey            LONG
ScrollUpKey             LONG
ScrollDownKey           LONG
AutoCompleteField       &STRING
LengthAutoCompleteField LONG
AutoCompleteKeyValue    &STRING
AutoCompleteKeyPosition &STRING
EntryState              LONG
FileAccess              &IFileAccess
CursorPosition          LONG

Construct               PROCEDURE()
Destruct                PROCEDURE(),VIRTUAL
Init                    PROCEDURE(LONG Control, *STRING AutoCompleteField, LONG LookupHotkey, LONG ScrollUpKey, LONG ScrollDownKey, LONG PositionKeyLength, *IFileAccess FileAccess)
TakeEvent               PROCEDURE(),LONG,PROC
GetValueEntered         PROCEDURE(),STRING
JoinStrings             PROCEDURE(STRING ScreenText, STRING LookupText, LONG CursorPos),STRING
GetCursorPosition       PROCEDURE(LONG InternalYN = 0),LONG
                    END


    _EndOfInclude_
