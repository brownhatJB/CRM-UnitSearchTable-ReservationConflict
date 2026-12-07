/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : Nisha Tony
 * @group             :
 * @last modified on  : 06-05-2024
 * @last modified by  : Nisha Tony
 **/
@isTest
public with sharing class GetSelectedUnitsUnitSearchTest {
    @testSetup
    static void setupTestData() {
         // Create a Project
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

        // Create Properties
        Properties__c property = new Properties__c(
            Name = 'Test Property',
            Project__c = project.Id,
            Stage__c = 'Completed',
            UOM__c = 'Sq. Meter',
            Total_Area__c = 100
        );
        insert property;

        // Create Units
        List<Units__c> unitList = new List<Units__c>();
        for (Integer i = 0; i < 5; i++) {
            unitList.add(new Units__c(
                Name = 'Unit' + i,
                Status__c = 'Available',
            Project__c = project.Id,
            Properties__c = property.Id,
            View__c = 'Palm View',
            Type__c = 'Apartment',
            Bedrooms__c = 1,
            Unit_Price__c = 300000,
            Total_Area__c = 1000,
            Floor__c = 3
            ));
        }
        insert unitList;
    }

    @isTest
    static void testGetSelectedUnits() {
        // Retrieve the unit IDs to be used in the test
        List<Units__c> units = [SELECT Id FROM Units__c WHERE Status__c = 'Available' LIMIT 3];
        List<Id> unitIds = new List<Id>();
        for (Units__c unit : units) {
            unitIds.add(unit.Id);
        }
        // Call the method to test
        Test.startTest();
        List<Units__c> selectedUnits = GetSelectedUnitsUnitSearch.getSelectedUnits(unitIds);
        Test.stopTest();

        for (Units__c unit : selectedUnits) {
            System.assert(unitIds.contains(unit.Id), 'Unit ID mismatch');
            System.assertNotEquals(null, unit.Name, 'Unit name should not be null');
            System.assertNotEquals(null, unit.Type__c, 'Unit type should not be null');
            System.assertNotEquals(null, unit.Unit_Price__c, 'Unit price should not be null');
        }
    }    
}