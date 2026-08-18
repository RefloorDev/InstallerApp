CREATE TABLE UserData (
        SalespersonID varchar,
       SalespersonName varchar,
       ShowCustomerPhone varchar,
       isParentStaff INTEGER DEFAULT 0,
       installer_user INTEGER DEFAULT 0
  );
CREATE TABLE RememberMe (
       email TEXT,
       password TEXT,
       isRemember INTEGER
  );
CREATE TABLE LoginCredentials (
       email TEXT,
       password TEXT
  );