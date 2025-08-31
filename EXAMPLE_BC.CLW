  MEMBER('example.clw')

  PRAGMA('define(init_priority=>3)')

  MAP
    MODULE('example_BC0.CLW')
example_BC0:DctInit             PROCEDURE()
example_BC0:DctKill             PROCEDURE()
example_BC0:FilesInit           PROCEDURE()
    END
  END

DctInit PROCEDURE()
  CODE
  example_BC0:DctInit
  example_BC0:FilesInit


DctKill PROCEDURE()
  CODE
  example_BC0:DctKill

