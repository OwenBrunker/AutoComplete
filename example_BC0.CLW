  MEMBER('example.clw')

  INCLUDE('ABFILE.INC'),ONCE

  MAP
example_BC0:DctInit    PROCEDURE()
example_BC0:DctKill    PROCEDURE()
example_BC0:FilesInit  PROCEDURE()
  END

Hide:Access:People   CLASS(FileManager),TYPE               ! FileManager for People
Init                   PROCEDURE(),DERIVED
Kill                   PROCEDURE(),DERIVED
UseFile                PROCEDURE(BYTE UseType = UseType:Uses),BYTE,PROC,DERIVED
                     END


Hide:Relate:People   CLASS(RelationManager),TYPE           ! RelationManager for People
Init                   PROCEDURE
Kill                   PROCEDURE(),DERIVED
                     END


_Hide:Access:People  &Hide:Access:People,AUTO,THREAD
_Hide:Relate:People  &Hide:Relate:People,AUTO,THREAD


example_BC0:DctInit PROCEDURE()
  CODE
  _Hide:Access:People &= NEW(Hide:Access:People)
  _Hide:Relate:People &= NEW(Hide:Relate:People)
  Relate:People &= _Hide:Relate:People


example_BC0:FilesInit PROCEDURE()
  CODE
  _Hide:Relate:People.Init


example_BC0:DctKill PROCEDURE()
  CODE
  _Hide:Relate:People.Kill
  DISPOSE(_Hide:Relate:People)


Hide:Relate:People.Init PROCEDURE()
  CODE
  _Hide:Access:People.Init
  SELF.Init(Access:People,1)


Hide:Access:People.Init PROCEDURE

  CODE
  SELF.Initialized = False
  SELF.Buffer &= Peo:Record
  SELF.FileNameValue = 'People'
  SELF.SetErrors(GlobalErrors)
  SELF.File &= People
  PARENT.Init
  Access:People &= SELF


Hide:Access:People.Kill PROCEDURE

  CODE
  PARENT.Kill
  Access:People &= NULL                                    ! File manager has been destroyed to assign null, it is an error to reference this after this point


Hide:Access:People.UseFile PROCEDURE(BYTE UseType = UseType:Uses)

ReturnValue          BYTE,AUTO

  CODE
  IF UseType ~= UseType:Initialize
    SELF.UseFile(UseType:Initialize)                       !Recursive call to ensure initialization takes place
  END
  IF UseType = UseType:Initialize AND ~SELF.Initialized
    SELF.InUseFile = True
    SELF.Init(People,GlobalErrors)
    SELF.Create = 1
    SELF.LockRecover = 10
    SELF.AddKey(Peo:KeyId,'Peo:KeyId',1)
    SELF.AddKey(Peo:KeyName,'Peo:KeyName',0)
  END
                                                           !SELF.InUseFile will be set to False in PARENT
  ReturnValue = PARENT.UseFile(UseType)
  RETURN ReturnValue


Hide:Relate:People.Kill PROCEDURE

  CODE
  _Hide:Access:People.Kill                                 ! Kill the file manager
  PARENT.Kill
  Relate:People &= NULL                                    ! Assign NULL to the RelationManager's FileManager reference, it is an error to reference this after this point
  DISPOSE(_Hide:Access:People)                             ! destroy the file manager

