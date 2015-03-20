--https://www.simple-talk.com/sql/t-sql-programming/solving-complex-t-sql-problems,-step-by-step/

Declare @StaffHours Table
( 
      StaffMember CHAR(1) , 
      EventDate DATE , 
      EventTime TIME , 
      EventType VARCHAR(5) 
   ); 
  
   INSERT INTO @StaffHours
   ( StaffMember, EventDate, EventTime, EventType ) 
VALUES 
   ( 'A', '2013-01-07', '08:00', 'Enter' ), 
   ( 'B', '2013-01-07', '08:10', 'Enter' ), 
   ( 'A', '2013-01-07', '11:30', 'Exit' ), 
   ( 'A', '2013-01-07', '11:35', 'Exit' ), 
   ( 'A', '2013-01-07', '12:45', 'Enter' ), 
   ( 'B', '2013-01-07', '16:45', 'Exit' ) ,
   ( 'A', '2013-01-07', '17:30', 'Exit' ),
   ( 'A', '2013-01-07', '1:00', 'Exit' ),
   ( 'C', '2013-01-07', '08:33', 'Enter' ), 
   ( 'C', '2013-01-07', '17:33', 'Exit' ), 
   ( 'C', '2013-01-07', '17:35', 'Exit' );
  
  select * from @StaffHours;
   
  Declare @Level1 Table
( 
      StaffMember CHAR(1) , 
      EventDateTime DATETIME , 
      EventType VARCHAR(5) ,
     RowNum int 
   ); 
      INSERT INTO  @Level1
      
   SELECT StaffMember , 
                     CAST(EventDate AS DATETIME) 
                     +   CAST(EventTime AS DATETIME) AS EventDateTime , EventType , 
                     ROW_NUMBER() OVER ( PARTITION BY StaffMember 
                                  ORDER BY EventDate, EventTime ) AS RowNum 
              FROM @StaffHours 
               
              
             Select * from @level1  
 --Level 2            
             
              SELECT   A.StaffMember , 
                       A.EventDateTime , 
                       A.EventType , 
                       COALESCE(LastVal.EventType, 'N/A') AS LastEvent , 
                       COALESCE(NextVal.EventType, 'N/A') AS NextEvent 
              FROM @Level1 A 
                   LEFT JOIN @Level1 LastVal 
                      ON A.StaffMember = LastVal.StaffMember 
                         AND A.RowNum - 1 = LastVal.RowNum 
                   LEFT JOIN @Level1 NextVal 
                      ON A.StaffMember = NextVal.StaffMember 
                         AND A.RowNum + 1 = NextVal.RowNum 
                         