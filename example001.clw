

   MEMBER('example.clw')                                   ! This is a MEMBER module


   INCLUDE('ABBROWSE.INC'),ONCE
   INCLUDE('ABPOPUP.INC'),ONCE
   INCLUDE('ABRESIZE.INC'),ONCE
   INCLUDE('ABTOOLBA.INC'),ONCE
   INCLUDE('ABWINDOW.INC'),ONCE

                     MAP
                       INCLUDE('EXAMPLE001.INC'),ONCE        !Local module procedure declarations
                     END


!!! <summary>
!!! Generated from procedure template - Source
!!! </summary>
Main                 PROCEDURE                             ! Declare Procedure

  CODE
        MainWindow()
        
!!! <summary>
!!! Generated from procedure template - Window
!!! </summary>
MainWindow PROCEDURE 

NameLookup           STRING(50)                            ! 
Window               WINDOW('Caption'),AT(,,361,206),FONT('Segoe UI',9),GRAY
                       MENUBAR,USE(?MENUBAR1)
                         ITEM('Edit Data'),USE(?EditTestData)
                       END
                       PROMPT('Name:'),AT(7,31),USE(?Peo:Name:Prompt)
                       ENTRY(@s50),AT(57,31,183,10),USE(NameLookup),IMM
                       PROMPT('Address:'),AT(7,46),USE(?Peo:Address:Prompt)
                       ENTRY(@s50),AT(57,45,183,10),USE(Peo:Address),READONLY
                       PROMPT('City:'),AT(7,60),USE(?Peo:City:Prompt)
                       ENTRY(@s50),AT(57,60,183,10),USE(Peo:City),READONLY
                       PROMPT('Postal Code:'),AT(250,60),USE(?Peo:PostalCode:Prompt)
                       ENTRY(@s10),AT(292,60,43,10),USE(Peo:PostalCode),READONLY
                       PROMPT('Comments:'),AT(7,75),USE(?Peo:Comments:Prompt)
                       TEXT,AT(57,74,295,106),USE(Peo:Comments),VSCROLL,READONLY
                       PROMPT('Id:'),AT(280,33),USE(?Peo:Id:Prompt)
                       ENTRY(@n-14),AT(292,31,60,10),USE(Peo:Id),RIGHT(1),READONLY,SKIP
                     END

ThisWindow           CLASS(WindowManager)
Init                   PROCEDURE(),BYTE,PROC,DERIVED
Kill                   PROCEDURE(),BYTE,PROC,DERIVED
TakeAccepted           PROCEDURE(),BYTE,PROC,DERIVED
TakeEvent              PROCEDURE(),BYTE,PROC,DERIVED
                     END

Toolbar              ToolbarClass
AutoComplete:Name       AutoComplete
AutoComplete:Name:FileIO  class,implements(IFileAccess)
                          end


  CODE
? DEBUGHOOK(People:Record)
  GlobalResponse = ThisWindow.Run()                        ! Opens the window and starts an Accept Loop

!---------------------------------------------------------------------------
DefineListboxStyle ROUTINE
!|
!| This routine create all the styles to be shared in this window
!| It`s called after the window open
!|
!---------------------------------------------------------------------------

ThisWindow.Init PROCEDURE

ReturnValue          BYTE,AUTO

  CODE
  GlobalErrors.SetProcedureName('MainWindow')
  SELF.Request = GlobalRequest                             ! Store the incoming request
  ReturnValue = PARENT.Init()
  IF ReturnValue THEN RETURN ReturnValue.
  SELF.FirstField = ?Peo:Name:Prompt
  SELF.VCRRequest &= VCRRequest
  SELF.Errors &= GlobalErrors                              ! Set this windows ErrorManager to the global ErrorManager
  SELF.AddItem(Toolbar)
  CLEAR(GlobalRequest)                                     ! Clear GlobalRequest after storing locally
  CLEAR(GlobalResponse)
  Relate:People.Open()                                     ! File People used by this procedure, so make sure it's RelationManager is open
  SELF.FilesOpened = True
  SELF.Open(Window)                                        ! Open window
  Do DefineListboxStyle
  INIMgr.Fetch('MainWindow',Window)                        ! Restore window settings from non-volatile store
  SELF.SetAlerts()
        AutoComplete:Name.Init(?NameLookup, NameLookup, CtrlAltL, UpKey, DownKey, 100, AutoComplete:Name:FileIO.IFileAccess)
        
  RETURN ReturnValue


ThisWindow.Kill PROCEDURE

ReturnValue          BYTE,AUTO

  CODE
  ReturnValue = PARENT.Kill()
  IF ReturnValue THEN RETURN ReturnValue.
  IF SELF.FilesOpened
    Relate:People.Close()
  END
  IF SELF.Opened
    INIMgr.Update('MainWindow',Window)                     ! Save window data to non-volatile store
  END
  GlobalErrors.SetProcedureName
  RETURN ReturnValue


ThisWindow.TakeAccepted PROCEDURE

ReturnValue          BYTE,AUTO

Looped BYTE
  CODE
  LOOP                                                     ! This method receive all EVENT:Accepted's
    IF Looped
      RETURN Level:Notify
    ELSE
      Looped = 1
    END
  ReturnValue = PARENT.TakeAccepted()
    CASE ACCEPTED()
    OF ?EditTestData
      ThisWindow.Update()
      START(TestDataBrowse, 25000)
      ThisWindow.Reset
    OF ?NameLookup
        Peo:Name = AutoComplete:Name.GetValueEntered()
        get(People, Peo:KeyName)
        if errorcode() then clear(Peo:Record).
        
        self.Reset()
        
    END
    RETURN ReturnValue
  END
  ReturnValue = Level:Fatal
  RETURN ReturnValue


ThisWindow.TakeEvent PROCEDURE

ReturnValue          BYTE,AUTO

Looped BYTE
  CODE
  LOOP                                                     ! This method receives all events
    IF Looped
      RETURN Level:Notify
    ELSE
      Looped = 1
    END
        if AutoComplete:Name.TakeEvent() = TRUE
            cycle
        end
        
        
  ReturnValue = PARENT.TakeEvent()
    RETURN ReturnValue
  END
  ReturnValue = Level:Fatal
  RETURN ReturnValue

AutoComplete:Name:FileIO.IFileAccess.LookAhead     PROCEDURE(STRING AutoCompleteSegment, *STRING KeyField, *STRING RecordPos)
returnValue                                     BOOL
    CODE
        returnValue = true
        clear(Peo:Record, -1)
        Peo:Name = AutoCompleteSegment
        set(Peo:KeyName, Peo:KeyName)
        loop
            next(People)
            if errorcode() <> 0
                returnValue = false
                break
            end
            if lower(AutoCompleteSegment) <> sub(lower(Peo:Name), 1, len(clip(AutoCompleteSegment)))
                returnValue = false
                break
            end
            
            KeyField = Peo:Name
            RecordPos = position(Peo:KeyName)
            
        while false
        
        
        return(returnValue)
        
AutoComplete:Name:FileIO.IFileAccess.TakeLookup              PROCEDURE(STRING AutoCompleteSegment, *STRING KeyField, *STRING RecordPos)
returnValue                                     BOOL
    CODE
        returnValue = false
        clear(Peo:Record, -1)
        Peo:Name = AutoCompleteSegment
        set(Peo:KeyName, Peo:KeyName)
        loop
            next(People)
            if errorcode() <> 0
                break
            end
            
            GlobalRequest = SelectRecord
            
            TestDataBrowse()
            if GlobalResponse = RequestCancelled
                break
            end
            
            KeyField = Peo:Name
            RecordPos = position(Peo:KeyName)
            
            returnValue = true
        while false
        
        return(returnValue)
        
AutoComplete:Name:FileIO.IFileAccess.TakeScrollUp            PROCEDURE(*STRING KeyField, *STRING RecordPos)
returnValue                                     BOOL
    CODE
        returnValue = true
        clear(Peo:Record, -1)
        Peo:Name = KeyField
        reset(Peo:KeyName, RecordPos)
        skip(People, -1)
        loop
            previous(People)
            if errorcode() <> 0
                returnValue = false
                break
            end
            
            KeyField = Peo:Name
            RecordPos = position(Peo:KeyName)
            
        while false
        
AutoComplete:Name:FileIO.IFileAccess.TakeScrollDown          PROCEDURE(*STRING KeyField, *STRING RecordPos)
returnValue                                     BOOL
    CODE
        returnValue = true
        clear(Peo:Record, -1)
        Peo:Name = KeyField
        reset(Peo:KeyName, RecordPos)
        skip(People, 1)
        loop
            next(People)
            if errorcode() <> 0
                returnValue = false
                break
            end
            
            KeyField = Peo:Name
            RecordPos = position(Peo:KeyName)
            
        while false
        
AutoComplete:Name:FileIO.IFileAccess.IsDuplicatesExist       PROCEDURE(STRING AutoCompleteSegment)
returnValue                                     BOOL
    CODE
        return(returnValue)
        

!!! <summary>
!!! Generated from procedure template - Browse
!!! </summary>
TestDataBrowse PROCEDURE 

BRW1::View:Browse    VIEW(People)
                       PROJECT(Peo:Name)
                       PROJECT(Peo:Id)
                     END
Queue:Browse         QUEUE                            !Queue declaration for browse/combo box using ?List
Peo:Name               LIKE(Peo:Name)                 !List box control field - type derived from field
Peo:Id                 LIKE(Peo:Id)                   !List box control field - type derived from field
Mark                   BYTE                           !Entry's marked status
ViewPosition           STRING(1024)                   !Entry's view position
                     END
BrowseWindow         WINDOW('Browse Records'),AT(0,0,287,127),GRAY,SYSTEM
                       LIST,AT(5,5,235,100),USE(?List),HVSCROLL,FORMAT('200L(2)|M~Name~L(0)@s50@60L(2)|M~Id~L(1)@n-14@'), |
  FROM(Queue:Browse),IMM,MSG('Browsing Records')
                       BUTTON('&Insert'),AT(244,22,40,12),USE(?Insert)
                       BUTTON('&Change'),AT(244,38,40,12),USE(?Change),DEFAULT
                       BUTTON('&Delete'),AT(244,52,40,12),USE(?Delete)
                       BUTTON('Close'),AT(244,94,40,12),USE(?Close)
                       PROMPT('Name:'),AT(4,108),USE(?Peo:Name:Prompt)
                       ENTRY(@s50),AT(29,108,186,10),USE(Peo:Name)
                       BUTTON('&Select'),AT(244,4,40,12),USE(?Select)
                     END

ThisWindow           CLASS(WindowManager)
Init                   PROCEDURE(),BYTE,PROC,DERIVED
Kill                   PROCEDURE(),BYTE,PROC,DERIVED
Run                    PROCEDURE(USHORT Number,BYTE Request),BYTE,PROC,DERIVED
                     END

Toolbar              ToolbarClass
BRW1                 CLASS(BrowseClass)                    ! Browse using ?List
Q                      &Queue:Browse                  !Reference to browse queue
Init                   PROCEDURE(SIGNED ListBox,*STRING Posit,VIEW V,QUEUE Q,RelationManager RM,WindowManager WM)
                     END

BRW1::Sort0:Locator  EntryLocatorClass                     ! Default Locator

  CODE
? DEBUGHOOK(People:Record)
  GlobalResponse = ThisWindow.Run()                        ! Opens the window and starts an Accept Loop

!---------------------------------------------------------------------------
DefineListboxStyle ROUTINE
!|
!| This routine create all the styles to be shared in this window
!| It`s called after the window open
!|
!---------------------------------------------------------------------------

ThisWindow.Init PROCEDURE

ReturnValue          BYTE,AUTO

  CODE
  GlobalErrors.SetProcedureName('TestDataBrowse')
  SELF.Request = GlobalRequest                             ! Store the incoming request
  ReturnValue = PARENT.Init()
  IF ReturnValue THEN RETURN ReturnValue.
  SELF.FirstField = ?List
  SELF.VCRRequest &= VCRRequest
  SELF.Errors &= GlobalErrors                              ! Set this windows ErrorManager to the global ErrorManager
  SELF.AddItem(Toolbar)
  CLEAR(GlobalRequest)                                     ! Clear GlobalRequest after storing locally
  CLEAR(GlobalResponse)
  IF SELF.Request = SelectRecord
     SELF.AddItem(?Close,RequestCancelled)                 ! Add the close control to the window manger
  ELSE
     SELF.AddItem(?Close,RequestCompleted)                 ! Add the close control to the window manger
  END
  Relate:People.Open()                                     ! File People used by this procedure, so make sure it's RelationManager is open
  SELF.FilesOpened = True
  BRW1.Init(?List,Queue:Browse.ViewPosition,BRW1::View:Browse,Queue:Browse,Relate:People,SELF) ! Initialize the browse manager
  SELF.Open(BrowseWindow)                                  ! Open window
  Do DefineListboxStyle
  BRW1.Q &= Queue:Browse
  BRW1.AddSortOrder(,Peo:KeyName)                          ! Add the sort order for Peo:KeyName for sort order 1
  BRW1.AddLocator(BRW1::Sort0:Locator)                     ! Browse has a locator for sort order 1
  BRW1::Sort0:Locator.Init(?Peo:Name,Peo:Name,1,BRW1)      ! Initialize the browse locator using ?Peo:Name using key: Peo:KeyName , Peo:Name
  BRW1.AddField(Peo:Name,BRW1.Q.Peo:Name)                  ! Field Peo:Name is a hot field or requires assignment from browse
  BRW1.AddField(Peo:Id,BRW1.Q.Peo:Id)                      ! Field Peo:Id is a hot field or requires assignment from browse
  INIMgr.Fetch('TestDataBrowse',BrowseWindow)              ! Restore window settings from non-volatile store
  BRW1.AskProcedure = 1                                    ! Will call: TestDataUpdate
  BRW1.AddToolbarTarget(Toolbar)                           ! Browse accepts toolbar control
  SELF.SetAlerts()
  RETURN ReturnValue


ThisWindow.Kill PROCEDURE

ReturnValue          BYTE,AUTO

  CODE
  ReturnValue = PARENT.Kill()
  IF ReturnValue THEN RETURN ReturnValue.
  IF SELF.FilesOpened
    Relate:People.Close()
  END
  IF SELF.Opened
    INIMgr.Update('TestDataBrowse',BrowseWindow)           ! Save window data to non-volatile store
  END
  GlobalErrors.SetProcedureName
  RETURN ReturnValue


ThisWindow.Run PROCEDURE(USHORT Number,BYTE Request)

ReturnValue          BYTE,AUTO

  CODE
  ReturnValue = PARENT.Run(Number,Request)
  IF SELF.Request = ViewRecord
    ReturnValue = RequestCancelled                         ! Always return RequestCancelled if the form was opened in ViewRecord mode
  ELSE
    GlobalRequest = Request
    TestDataUpdate
    ReturnValue = GlobalResponse
  END
  RETURN ReturnValue


BRW1.Init PROCEDURE(SIGNED ListBox,*STRING Posit,VIEW V,QUEUE Q,RelationManager RM,WindowManager WM)

  CODE
  SELF.SelectControl = ?Select
  PARENT.Init(ListBox,Posit,V,Q,RM,WM)
  IF WM.Request <> ViewRecord                              ! If called for anything other than ViewMode, make the insert, change & delete controls available
    SELF.InsertControl=?Insert
    SELF.ChangeControl=?Change
    SELF.DeleteControl=?Delete
  END

!!! <summary>
!!! Generated from procedure template - Window
!!! Form People
!!! </summary>
TestDataUpdate PROCEDURE 

CurrentTab           STRING(80)                            ! 
ActionMessage        CSTRING(40)                           ! 
History::Peo:Record  LIKE(Peo:RECORD),THREAD
QuickWindow          WINDOW('Form People'),AT(,,358,243),FONT('Microsoft Sans Serif',8,,FONT:regular,CHARSET:DEFAULT), |
  RESIZE,CENTER,GRAY,IMM,HLP('TestDataUpdate'),SYSTEM
                       SHEET,AT(4,4,350,100),USE(?CurrentTab)
                         TAB('&1) General'),USE(?Tab:1)
                           PROMPT('Id:'),AT(8,20),USE(?Peo:Id:Prompt),TRN
                           ENTRY(@n-14),AT(61,20,64,10),USE(Peo:Id),RIGHT(1),READONLY,SKIP
                           PROMPT('Name:'),AT(8,34),USE(?Peo:Name:Prompt),TRN
                           ENTRY(@s50),AT(61,34,204,10),USE(Peo:Name)
                           PROMPT('Address:'),AT(8,48),USE(?Peo:Address:Prompt),TRN
                           ENTRY(@s50),AT(61,48,204,10),USE(Peo:Address)
                           PROMPT('City:'),AT(8,62),USE(?Peo:City:Prompt),TRN
                           ENTRY(@s50),AT(61,62,204,10),USE(Peo:City)
                           PROMPT('Postal Code:'),AT(8,76),USE(?Peo:PostalCode:Prompt),TRN
                           ENTRY(@s10),AT(61,76,44,10),USE(Peo:PostalCode)
                           PROMPT('Comments:'),AT(8,90),USE(?Peo:Comments:Prompt),TRN
                           TEXT,AT(61,90,289,133),USE(Peo:Comments),VSCROLL
                         END
                       END
                       BUTTON('&OK'),AT(196,227,49,14),USE(?OK),LEFT,ICON('WAOK.ICO'),DEFAULT,FLAT,MSG('Accept dat' & |
  'a and close the window'),TIP('Accept data and close the window')
                       BUTTON('&Cancel'),AT(249,227,49,14),USE(?Cancel),LEFT,ICON('WACANCEL.ICO'),FLAT,MSG('Cancel operation'), |
  TIP('Cancel operation')
                       BUTTON('&Help'),AT(303,227,49,14),USE(?Help),LEFT,ICON('WAHELP.ICO'),FLAT,MSG('See Help Window'), |
  STD(STD:Help),TIP('See Help Window')
                     END

ThisWindow           CLASS(WindowManager)
Ask                    PROCEDURE(),DERIVED
Init                   PROCEDURE(),BYTE,PROC,DERIVED
Kill                   PROCEDURE(),BYTE,PROC,DERIVED
Run                    PROCEDURE(),BYTE,PROC,DERIVED
TakeAccepted           PROCEDURE(),BYTE,PROC,DERIVED
                     END

Toolbar              ToolbarClass
Resizer              CLASS(WindowResizeClass)
Init                   PROCEDURE(BYTE AppStrategy=AppStrategy:Resize,BYTE SetWindowMinSize=False,BYTE SetWindowMaxSize=False)
                     END

CurCtrlFeq          LONG
FieldColorQueue     QUEUE
Feq                   LONG
OldColor              LONG
                    END

  CODE
? DEBUGHOOK(People:Record)
  GlobalResponse = ThisWindow.Run()                        ! Opens the window and starts an Accept Loop

!---------------------------------------------------------------------------
DefineListboxStyle ROUTINE
!|
!| This routine create all the styles to be shared in this window
!| It`s called after the window open
!|
!---------------------------------------------------------------------------

ThisWindow.Ask PROCEDURE

  CODE
  CASE SELF.Request                                        ! Configure the action message text
  OF ViewRecord
    ActionMessage = 'View Record'
  OF InsertRecord
    ActionMessage = 'Record Will Be Added'
  OF ChangeRecord
    ActionMessage = 'Record Will Be Changed'
  END
  QuickWindow{PROP:Text} = ActionMessage                   ! Display status message in title bar
  PARENT.Ask


ThisWindow.Init PROCEDURE

ReturnValue          BYTE,AUTO

  CODE
  GlobalErrors.SetProcedureName('TestDataUpdate')
  SELF.Request = GlobalRequest                             ! Store the incoming request
  ReturnValue = PARENT.Init()
  IF ReturnValue THEN RETURN ReturnValue.
  SELF.FirstField = ?Peo:Id:Prompt
  SELF.VCRRequest &= VCRRequest
  SELF.Errors &= GlobalErrors                              ! Set this windows ErrorManager to the global ErrorManager
  SELF.AddItem(Toolbar)
  CLEAR(GlobalRequest)                                     ! Clear GlobalRequest after storing locally
  CLEAR(GlobalResponse)
  SELF.HistoryKey = CtrlH
  SELF.AddHistoryFile(Peo:Record,History::Peo:Record)
  SELF.AddHistoryField(?Peo:Id,1)
  SELF.AddHistoryField(?Peo:Name,2)
  SELF.AddHistoryField(?Peo:Address,3)
  SELF.AddHistoryField(?Peo:City,4)
  SELF.AddHistoryField(?Peo:PostalCode,5)
  SELF.AddHistoryField(?Peo:Comments,6)
  SELF.AddUpdateFile(Access:People)
  SELF.AddItem(?Cancel,RequestCancelled)                   ! Add the cancel control to the window manager
  Relate:People.Open()                                     ! File People used by this procedure, so make sure it's RelationManager is open
  SELF.FilesOpened = True
  SELF.Primary &= Relate:People
  IF SELF.Request = ViewRecord AND NOT SELF.BatchProcessing ! Setup actions for ViewOnly Mode
    SELF.InsertAction = Insert:None
    SELF.DeleteAction = Delete:None
    SELF.ChangeAction = Change:None
    SELF.CancelAction = Cancel:Cancel
    SELF.OkControl = 0
  ELSE
    SELF.ChangeAction = Change:Caller                      ! Changes allowed
    SELF.CancelAction = Cancel:Cancel+Cancel:Query         ! Confirm cancel
    SELF.OkControl = ?OK
    IF SELF.PrimeUpdate() THEN RETURN Level:Notify.
  END
  SELF.Open(QuickWindow)                                   ! Open window
  Do DefineListboxStyle
  IF SELF.Request = ViewRecord                             ! Configure controls for View Only mode
    ?Peo:Id{PROP:ReadOnly} = True
    ?Peo:Name{PROP:ReadOnly} = True
    ?Peo:Address{PROP:ReadOnly} = True
    ?Peo:City{PROP:ReadOnly} = True
    ?Peo:PostalCode{PROP:ReadOnly} = True
    ?Peo:Comments{PROP:ReadOnly} = True
  END
  Resizer.Init(AppStrategy:Surface,Resize:SetMinSize)      ! Controls like list boxes will resize, whilst controls like buttons will move
  SELF.AddItem(Resizer)                                    ! Add resizer to window manager
  INIMgr.Fetch('TestDataUpdate',QuickWindow)               ! Restore window settings from non-volatile store
  Resizer.Resize                                           ! Reset required after window size altered by INI manager
  SELF.SetAlerts()
  RETURN ReturnValue


ThisWindow.Kill PROCEDURE

ReturnValue          BYTE,AUTO

  CODE
  ReturnValue = PARENT.Kill()
  IF ReturnValue THEN RETURN ReturnValue.
  IF SELF.FilesOpened
    Relate:People.Close()
  END
  IF SELF.Opened
    INIMgr.Update('TestDataUpdate',QuickWindow)            ! Save window data to non-volatile store
  END
  GlobalErrors.SetProcedureName
  RETURN ReturnValue


ThisWindow.Run PROCEDURE

ReturnValue          BYTE,AUTO

  CODE
  ReturnValue = PARENT.Run()
  IF SELF.Request = ViewRecord                             ! In View Only mode always signal RequestCancelled
    ReturnValue = RequestCancelled
  END
  RETURN ReturnValue


ThisWindow.TakeAccepted PROCEDURE

ReturnValue          BYTE,AUTO

Looped BYTE
  CODE
  LOOP                                                     ! This method receive all EVENT:Accepted's
    IF Looped
      RETURN Level:Notify
    ELSE
      Looped = 1
    END
  ReturnValue = PARENT.TakeAccepted()
    CASE ACCEPTED()
    OF ?OK
      ThisWindow.Update()
      IF SELF.Request = ViewRecord AND NOT SELF.BatchProcessing THEN
         POST(EVENT:CloseWindow)
      END
    END
    RETURN ReturnValue
  END
  ReturnValue = Level:Fatal
  RETURN ReturnValue


Resizer.Init PROCEDURE(BYTE AppStrategy=AppStrategy:Resize,BYTE SetWindowMinSize=False,BYTE SetWindowMaxSize=False)


  CODE
  PARENT.Init(AppStrategy,SetWindowMinSize,SetWindowMaxSize)
  SELF.SetParentDefaults()                                 ! Calculate default control parent-child relationships based upon their positions on the window

