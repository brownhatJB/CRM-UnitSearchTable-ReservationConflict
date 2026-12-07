/**
 * @module            : Real_Estate_Module
 * @description       : get parking units related to the property
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : UNIT SEARCH
 * @last modified on  : 05-26-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class GetParkingUnitsUnitSearch {
    /**
   * @description get  parking units related to selected unit
   * @param recordId
   * @return parking Units parking units under the same property
   */
  @AuraEnabled(cacheable=true)
  public static List<Units__c> parkingUnitsWire(String recordId) {
    try {
      Units__c selectedUnit = [
        SELECT Id, Properties__c
        FROM Units__c
        WHERE Id = :recordId
        WITH SECURITY_ENFORCED
        LIMIT 1
      ];
      String propertyId = selectedUnit.Properties__c;
      List<Units__c> parkingUnits = [
        SELECT
          Id,
          Name,
          Unit_Price__c,
          Parking_Type__c,
          Type__c,
          Status__c,
          Properties__c
        FROM Units__c
        WHERE
          Type__c = 'Parking'
          AND Status__c = 'Available'
          AND Properties__c = :propertyId
        WITH SECURITY_ENFORCED
        ORDER BY Name ASC
      ];
      return parkingUnits;
    } catch (Exception e) {
      throw new AuraHandledException(e.getMessage());
    }
  }
}