/**
 * @module            : Real_Estate_Module
 * @description       : get units to be displayed in property attribute update table with dynamic soql
 * @namespace         :
 * @author            : SREERAM.R AND Nisha Tony
 * @group             : Unit Search
 * @last modified on  : 05-30-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class PauUnitSearchDataRetrieve {
  /**
   * @description get filter class
   * @return FilterValues returns filter class
   */
  @AuraEnabled(cacheable=true)
  public static FilterValues getFilterValues() {
    return new FilterValues();
  }
  @AuraEnabled(cacheable=true)
  public static List<Units__c> getUnits(
    FilterValues filterValues,
    String unitStatus
  ) {
    String unitTypeFilter = '%' + filterValues.unitType + '%';
    String viewFilter = '%' + filterValues.view + '%';
    String propertyFilter = '%' + filterValues.property + '%';
    String projectFilter = '%' + filterValues.project + '%';
    String furnishStatusFilter = '%' + filterValues.furnishStatus + '%';
    String unitNameFilter = '%' + filterValues.unitName + '%';
    Integer bedroomFilter = filterValues.bedrooms;
    Decimal minPriceFilter = filterValues.minPrice;
    Decimal maxPriceFilter = filterValues.maxPrice;
    Decimal minAreaFilter = filterValues.minArea;
    Decimal maxAreaFilter = filterValues.maxArea;
    Integer floorNumberFilter = filterValues.floorNumber;

    String query = 'SELECT Id, Name, Type__c, Bedrooms__c, Unit_Price__c, Properties__r.Name, Unit_Price_Including_Tax__c, Properties__r.Property_Image_URL__c, View__c, Status__c, Total_Area__c, Floor__c, Furnishing_Status__c, Image__c, PropertyName__c, propertyImage__c, Tax_Value__c,Project__c,Project_Name__c,Project__r.Name FROM Units__c WHERE Name != null';

    if (unitStatus == 'Available') {
      query += ' AND Status__c IN (\'Available\', \'Unavailable\')';
    } else if (unitStatus == 'Blocked') {
      query += ' AND Status__c IN (\'Unavailable\', \'Blocked\')';
    } else if (unitStatus == 'AvailableBlocked') {
      query += ' AND Status__c IN (\'Available\', \'Blocked\')';
    }

    if (filterValues.unitType != null) {
      query += ' AND Type__c LIKE :unitTypeFilter';
    }

    if (filterValues.bedrooms != null) {
      query += ' AND Bedrooms__c = :bedroomFilter';
    }

    if (filterValues.minPrice != null) {
      query += ' AND Unit_Price_Including_Tax__c >= :minPriceFilter';
    }

    if (filterValues.maxPrice != null) {
      query += ' AND Unit_Price_Including_Tax__c <= :maxPriceFilter';
    }

    if (filterValues.property != null) {
      query += ' AND Properties__r.Name LIKE :propertyFilter';
    }

    if (filterValues.project != null) {
      query += ' AND Project__r.Name LIKE :projectFilter';
    }
      
    if (filterValues.view != null) {
      query += ' AND View__c LIKE :viewFilter';
    }

    if (filterValues.maxArea != null) {
      query += ' AND Total_Area__c <= :maxAreaFilter';
    }

    if (filterValues.minArea != null) {
      query += ' AND Total_Area__c >= :minAreaFilter';
    }

    if (filterValues.floorNumber != null) {
      query += ' AND Floor__c = :floorNumberFilter';
    }

    if (filterValues.furnishStatus != null) {
      query += ' AND Furnishing_Status__c LIKE :furnishStatusFilter';
    }

    if (filterValues.unitName != null) {
      query += ' AND Name LIKE :unitNameFilter';
    }

    return Database.query(query);
  }
}