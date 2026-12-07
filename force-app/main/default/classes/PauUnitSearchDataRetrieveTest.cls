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
public with sharing class PauUnitSearchDataRetrieveTest {
    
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
        Units__c unit1 = new Units__c(
            Name = 'Unit 1',
            Status__c = 'Available',
            Project__c = project.Id,
            Properties__c = property.Id,
            View__c = 'Palm View',
            Type__c = 'Apartment',
            Bedrooms__c = 2,
            Unit_Price__c = 500000,
           
            Total_Area__c = 1500,
            Floor__c = 5
            
        );
        insert unit1;

        Units__c unit2 = new Units__c(
            Name = 'Unit 2',
            Status__c = 'Blocked',
            Project__c = project.Id,
            Properties__c = property.Id,
            View__c = 'Palm View',
            Type__c = 'Villa',
            Bedrooms__c = 3,
            Unit_Price__c = 700000,
            
            Total_Area__c = 2000,
            Floor__c = 2
           
        );
        insert unit2;

        Units__c unit3 = new Units__c(
            Name = 'Unit 3',
            Status__c = 'Available',
            Project__c = project.Id,
            Properties__c = property.Id,
            View__c = 'Palm View',
            Type__c = 'Apartment',
            Bedrooms__c = 1,
            Unit_Price__c = 300000,
            
            Total_Area__c = 1000,
            Floor__c = 3
           
        );
        insert unit3;   
    }
    
    @isTest
    static void testGetFilterValues() {
        Test.startTest();
        FilterValues filters = PauUnitSearchDataRetrieve.getFilterValues();
        Test.stopTest();

        System.assertNotEquals(null, filters, 'FilterValues should not be null');
    }
    
    @isTest
    static void testGetUnitsWithAllFilters() {
        // Create a filter
        FilterValues filters = new FilterValues();
        filters.unitType = 'Apartment';
        filters.bedrooms = 2;
        filters.minPrice = 400000;
        filters.maxPrice = 600000;
        filters.property = 'Test Property';
        filters.view = 'Palm View';
        filters.minArea = 1000;
        filters.maxArea = 2000;
        filters.floorNumber = 5;
        filters.unitName = 'Unit 1';

        Test.startTest();
        List<Units__c> units = PauUnitSearchDataRetrieve.getUnits(filters, 'Available');
        Test.stopTest();

        System.assertEquals(1, units.size(), 'There should be one unit matching all filters');
        System.assertEquals('Unit 1', units[0].Name, 'The unit name should be Unit 1');
    }
   
    @isTest
    static void testGetUnitsWithPartialFilters() {
        // Create a filter
        FilterValues filters = new FilterValues();
        filters.minPrice = 600000;
        filters.maxPrice = 800000;

        Test.startTest();
        List<Units__c> units = PauUnitSearchDataRetrieve.getUnits(filters, 'Blocked');
        Test.stopTest();

        System.assertEquals(1, units.size(), 'There should be one unit matching the partial filters');
        System.assertEquals('Unit 2', units[0].Name, 'The unit name should be Unit 2');
    }

    @isTest
    static void testGetUnitsWithNoFilters() {
        // Create a filter
        FilterValues filters = new FilterValues();
        Test.startTest();
        List<Units__c> units = PauUnitSearchDataRetrieve.getUnits(filters, 'AvailableBlocked');
        Test.stopTest();

        System.assertEquals(3, units.size(), 'There should be three units available or blocked');
    }

    @isTest
    static void testGetUnitsWithNoMatchingFilters() {
        // Create a filter
        FilterValues filters = new FilterValues();
        filters.unitType = 'Penthouse';

        Test.startTest();
        List<Units__c> units = PauUnitSearchDataRetrieve.getUnits(filters, 'Available');
        Test.stopTest();

        System.assertEquals(0, units.size(), 'There should be no units matching the non-existing filters');
    }

    
}