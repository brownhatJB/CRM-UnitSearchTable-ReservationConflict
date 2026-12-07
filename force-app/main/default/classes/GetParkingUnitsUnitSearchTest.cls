/**
 * @module            : Real_Estate_Module
 * @description       : test class for GetParkingUnitsUnitSearch
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : UNIT SEARCH
 * @last modified on  : 06-11-2024
 * @last modified by  : SREERAM.R
 **/
@IsTest
public with sharing class GetParkingUnitsUnitSearchTest {
  @TestSetup
  static void makeData() {
    // Create project

    Project__c project = new Project__c(
      Name = 'Test Project',
      Stage__c = 'Completed',
      Country__c = 'India',
      State__c = 'Kerala',
      City__c = 'Kochi',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 1000.00,
      Broker_Commission__c = 3.00
    );
    insert project;
    // Create property

    Properties__c properties = new Properties__c(
      Name = 'Test Property',
      Project__c = project.Id,
      Stage__c = 'Completed',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 100
    );
    insert properties;
    // Create country

    Country__c testCountry = new Country__c(Name = 'Test Country');
    insert testCountry;
    // Create unit

    Units__c unit = new Units__c(
      Name = 'Unit 1',
      Status__c = 'Sold',
      Country__c = testCountry.Id,
      Project__c = project.Id,
      Properties__c = properties.Id,
      Batch_Handover_Flag__c = false,
      View__c = 'Palm View',
      Type__c = '',
      Current_Selling_Price__c = 123,
      Unit_Price__c = 123,
      UOM__c = 'Sq. Meter',
      Total_Area__c = 123
    );
    insert unit;
    // Create parking unit

    List<Units__c> parkingUnit = new List<Units__c>{
      new Units__c(
        Name = 'Unit 1',
        RecordTypeId = '012QH000000koBcYAI',  
        Status__c = 'Available',
        Country__c = testCountry.Id,
        Project__c = project.Id,
        Properties__c = properties.Id,
        Batch_Handover_Flag__c = false,
        View__c = 'Palm View',
        Type__c = 'Parking',
        Parking_Type__c = 'Open Parking',
        Parking_Area__c = 123,
        Current_Selling_Price__c = 123,
        Unit_Price__c = 123,
        UOM__c = 'Sq. Meter',
        Total_Area__c = 123
      ),
      new Units__c(
        Name = 'Unit 1',
        RecordTypeId = '012QH000000koBcYAI',   
        Status__c = 'Available',
        Country__c = testCountry.Id,
        Project__c = project.Id,
        Properties__c = properties.Id,
        Batch_Handover_Flag__c = false,
        View__c = 'Palm View',
        Type__c = 'Parking',
        Parking_Type__c = 'Open Parking',
        Parking_Area__c = 123,
        Current_Selling_Price__c = 123,
        Unit_Price__c = 123,
        UOM__c = 'Sq. Meter',
        Total_Area__c = 123
      ),
      new Units__c(
        Name = 'Unit 1',
        RecordTypeId = '012QH000000koBcYAI', 
        Status__c = 'Available',
        Country__c = testCountry.Id,
        Project__c = project.Id,
        Properties__c = properties.Id,
        Batch_Handover_Flag__c = false,
        View__c = 'Palm View',
        Type__c = 'Parking',
        Parking_Type__c = 'Open Parking',
        Parking_Area__c = 123,
        Current_Selling_Price__c = 123,
        Unit_Price__c = 123,
        UOM__c = 'Sq. Meter',
        Total_Area__c = 123
      )
    };
    insert parkingUnit;
  }
  @IsTest
  static void testMethodName() {
    Units__c unit = [
      SELECT Id
      FROM Units__c
      WHERE Type__c != 'Parking'
      LIMIT 1
    ];
    String unitId = unit.Id;
    Test.startTest();
    List<Units__c> parkingUnits = GetParkingUnitsUnitSearch.parkingUnitsWire(
      unitId
    );
    Test.stopTest();
    System.assertEquals(
      parkingUnits.size(),
      3,
      '=Returns 3 parking unit records'
    );
  }
}