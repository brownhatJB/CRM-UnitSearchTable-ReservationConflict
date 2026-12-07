/**
 * @module            : Real_Estate_Module
 * @description       : get selected units for unit search
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Unit Search
 * @last modified on  : 05-27-2024
 * @last modified by  : Nisha Tony
 **/
public with sharing class GetSelectedUnitsUnitSearch {
  /**
   * @description get units
   * @param unitIds get units details
   * @return units return unit records
   */
  @AuraEnabled(cacheable=true)
  public static List<Units__c> getSelectedUnits(List<Id> unitIds) {
    List<Units__c> units = new List<Units__c>();
      units = [
        SELECT
          Id,
          Name,
          Type__c,
          Bedrooms__c,
          Unit_Price__c,
          Properties__r.Name,
          Unit_Price_Including_Tax__c,
          Properties__r.Property_Image_URL__c,
          View__c,
          Total_Area__c,
          Floor__c,
          Furnishing_Status__c,
          Image__c,
          PropertyName__c,
          propertyImage__c,
          Default_Payment_Plan__c,
          Default_Payment_Plan__r.Name
        FROM Units__c
        WHERE Status__c = 'Available' AND Id IN :unitIds
        WITH USER_MODE
      ];
    return units;
  }
}