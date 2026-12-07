/**
 * @module             : Real_Estate_Module
 * @description        :
 * @namespace          :
 * @author             : Nisha
 * @group              : UNIT SEARCH
 * @last modified on   : 03-20-2025
 * @last modified by   : NISHA TONY
 **/
public with sharing class batchApexPAU implements Database.Batchable<sObject> {
    /**
   * @description Method used declare selectedRecordIds variable
   */
  @AuraEnabled
  public List<String> selectedRecordIds { get; set; }
  public List<Units__c> UNITLIST = new List<Units__c>();
      /**
   * @description Method used declare varPAUId variable
   */
  public Id varPAUId { get; set; }

    /**
   * @description Method used declare varPAUId variable
   * @param selectedrecordids list of selected unit ids
   * @param varpauid property attribute update record id
   */
  public batchApexPAU(List<String> selectedrecordids, Id varpauid) {
    this.selectedRecordIds = selectedrecordids;
    this.varPAUId = varpauid;
  }

      /**
   * @description Method used declare varPAUId variable
   * @param selectedRecordIds list of selected unit ids
   * @param varPAUId property attribute update record id
   */
  @AuraEnabled
  public static void createPAU(List<String> selectedRecordIds, Id varPAUId) {
    Id jobId = Database.executeBatch(
      new batchApexPAU(selectedRecordIds, varPAUId)
    );
  }

  /**
   * @description batch process start method
   * @param bc Database.BatchableContext of start method
   * @return Database.getQueryLocator(query) returns queried units
   */
  public Database.QueryLocator start(Database.BatchableContext bc) {
    String query = 'SELECT ID, Name,pfxisvs__Blocked_Reason__c, Unit_Price__c,Project__r.Name,Type__c,View__c,Status__c,Properties__r.Name,Total_Area__c,pfxisvs__Lead__c  FROM  Units__c WHERE ID  IN:selectedRecordIds';
    return Database.getQueryLocator(query);
  }


    /**
   * @description execute method inside the batch process
   * @param bc Database.BatchableContext of execute method
   * @param scope list of queried units
   */
  public void execute(Database.BatchableContext bc, List<Sobject> scope) {
    Property_Attribute_Update__c pauRecord = [
      SELECT
        Id,
        Update_Type__c,
        Update_Factor__c,
        Update_Value__c,
        Update_Field__c,
        Activity_Type__c,
        Blocked_For_User__c,
        pfxisvs__Blocked_For_Contact__c,
        PAU_Stages__c,
        Constant_Figure_Formula__c,
        pfxisvs__Blocked_Reason__c,
        Comments__c,
        Unblock_Reason__c,
        pfxisvs__Pau_Units_added__c,
        ownerId,
        pfxisvs__Lead__c
      FROM Property_Attribute_Update__c
      WHERE Id = :varPAUId
      WITH USER_MODE
      LIMIT 1
    ];
    pauRecord.PAU_Stages__c = 'Search PAU Units';
    pauRecord.pfxisvs__Pau_Units_added__c = true;  
    List<Property_Attribute_Update__c> pauToUpdate = new List<Property_Attribute_Update__c>();
    pauToUpdate.add(pauRecord);

    List<Property_Attribute_Update_Units__c> propertyAttributesUnitsToInsert = new List<Property_Attribute_Update_Units__c>();

    for (Units__c u : (List<Units__c>) scope) {
      // Extract relevant values from the Unit record
      Id unitId = u.Id;
      String unitName = u.Name;
      String project = u.Project__c;
      String property = u.Properties__c;
      String type = u.Type__c;
      String view = u.View__c;
      Decimal unitPrice = u.Unit_Price__c;
      Decimal totArea = u.Total_Area__c;
      String status = u.Status__c;

      // Create a new PropertyAttribute__c record based on the values
      Property_Attribute_Update_Units__c newPropertyAttributeUpdateUnits = new Property_Attribute_Update_Units__c(
        Unit_Name__c = unitName,
        Unit_No__c = unitId,
        Project__c = project,
        Properties__c = property,
        Unit_Price__c = unitPrice,
        Total_Area__c = totArea,
        View__c = view,
        Unit_Status__c = status,
        Type__c = type,
        Property_Attribute_Update__c = varPAUId
      );
      String activityType = pauRecord.Activity_Type__c;

      if (activityType == 'Update') {
        // Update logic based on the Update_Field__c value
        if (pauRecord != null && pauRecord.Update_Field__c != null) {
          String updateField = pauRecord.Update_Field__c;
          Decimal updateValue = pauRecord.Update_Value__c;
          String updateType = pauRecord.Update_Type__c;
          String updateFactor = pauRecord.Update_Factor__c;
          Decimal constFigure = pauRecord.Constant_Figure_Formula__c;

          // Update Current_Value__c based on the Update_Field__c
          if (updateField == 'Unit Price') {
            newPropertyAttributeUpdateUnits.Current_Value__c = unitPrice;
          } else if (updateField == 'Total Area') {
            newPropertyAttributeUpdateUnits.Current_Value__c = totArea;
          }
          // Calculate and update New_Value__c based on the Update_Type__c and Update_Factor__c
          if (updateField == 'Unit Price') {
            if (updateType == 'Amount') {
              if (updateFactor == 'Increase') {
                newPropertyAttributeUpdateUnits.New_Value__c =
                  newPropertyAttributeUpdateUnits.Current_Value__c +
                  updateValue;
              } else if (updateFactor == 'Decrease') {
                newPropertyAttributeUpdateUnits.New_Value__c =
                  newPropertyAttributeUpdateUnits.Current_Value__c -
                  updateValue;
              }
            } else if (updateType == 'Percentage') {
              if (updateFactor == 'Increase') {
                newPropertyAttributeUpdateUnits.New_Value__c =
                  newPropertyAttributeUpdateUnits.Current_Value__c +
                  ((newPropertyAttributeUpdateUnits.Current_Value__c *
                  updateValue) / 100);
              } else if (updateFactor == 'Decrease') {
                newPropertyAttributeUpdateUnits.New_Value__c =
                  newPropertyAttributeUpdateUnits.Current_Value__c -
                  ((newPropertyAttributeUpdateUnits.Current_Value__c *
                  updateValue) / 100);
              }
            }
            // Calculate unitPrice with constant figure

            // Include rounding based on the constant figure (888 or 1000)
            if (constFigure != null && constFigure != 0) {
              Decimal unitPriceWithConstant = newPropertyAttributeUpdateUnits.New_Value__c;
              Decimal roundingValue = constFigure;
              unitPriceWithConstant =
                Math.ceil(unitPriceWithConstant / roundingValue) *
                roundingValue;
              newPropertyAttributeUpdateUnits.New_Value__c = unitPriceWithConstant;
            }
          } else if (updateField == 'Total Area') {
            if (updateType == 'Amount') {
              if (updateFactor == 'Increase') {
                newPropertyAttributeUpdateUnits.New_Value__c =
                  newPropertyAttributeUpdateUnits.Total_Area__c + updateValue;
              } else if (updateFactor == 'Decrease') {
                newPropertyAttributeUpdateUnits.New_Value__c =
                  newPropertyAttributeUpdateUnits.Total_Area__c - updateValue;
              }
            } else if (updateType == 'Percentage') {
              if (updateFactor == 'Increase') {
                newPropertyAttributeUpdateUnits.New_Value__c =
                  newPropertyAttributeUpdateUnits.Current_Value__c +
                  ((newPropertyAttributeUpdateUnits.Current_Value__c *
                  updateValue) / 100);
              } else if (updateFactor == 'Decrease') {
                newPropertyAttributeUpdateUnits.New_Value__c =
                  newPropertyAttributeUpdateUnits.Current_Value__c -
                  ((newPropertyAttributeUpdateUnits.Current_Value__c *
                  updateValue) / 100);
              }
            }
          }
          // Update Difference___c
          newPropertyAttributeUpdateUnits.Difference__c = Math.abs(
            newPropertyAttributeUpdateUnits.Current_Value__c -
            newPropertyAttributeUpdateUnits.New_Value__c
          );
        }

        // Add the new Property_Attribute_Update_Units__c record to the list for bulk insertion

        propertyAttributesUnitsToInsert.add(newPropertyAttributeUpdateUnits);
      } else if (activityType == 'Block') {
        newPropertyAttributeUpdateUnits.Blocked_Unit_For__c = pauRecord.Blocked_For_User__c;
        newPropertyAttributeUpdateUnits.pfxisvs__Blocked_For_Contact__c = pauRecord.pfxisvs__Blocked_For_Contact__c;  
        newPropertyAttributeUpdateUnits.Unit_Status__c = 'Blocked';
        newPropertyAttributeUpdateUnits.Current_Value__c = unitPrice;
        newPropertyAttributeUpdateUnits.New_Value__c = unitPrice;
        newPropertyAttributeUpdateUnits.Difference__c = 0;
        newPropertyAttributeUpdateUnits.Blocked_Reason__c = pauRecord.Blocked_Reason__c;
        newPropertyAttributeUpdateUnits.Comment__c = pauRecord.Comments__c;
        newPropertyAttributeUpdateUnits.Unblock_Reason__c	= pauRecord.Unblock_Reason__c;
        newPropertyAttributeUpdateUnits.pfxisvs__Lead__c = pauRecord.pfxisvs__Lead__c;  
        // Add the new Property_Attribute_Update_Units__c record to the list for bulk insertion

        propertyAttributesUnitsToInsert.add(newPropertyAttributeUpdateUnits);
      } else if (activityType == 'Unblock') {
        newPropertyAttributeUpdateUnits.Blocked_Unit_For__c = null;
        newPropertyAttributeUpdateUnits.pfxisvs__Blocked_For_Contact__c = null;  
        newPropertyAttributeUpdateUnits.Unit_Status__c = 'Available';
        newPropertyAttributeUpdateUnits.Current_Value__c = unitPrice;
        newPropertyAttributeUpdateUnits.New_Value__c = unitPrice;
        newPropertyAttributeUpdateUnits.Difference__c = 0;
        newPropertyAttributeUpdateUnits.Blocked_Reason__c = pauRecord.Blocked_Reason__c;
        newPropertyAttributeUpdateUnits.Comment__c = pauRecord.Comments__c;
        newPropertyAttributeUpdateUnits.Unblock_Reason__c	= pauRecord.Unblock_Reason__c;
        newPropertyAttributeUpdateUnits.pfxisvs__Lead__c = null;   
        // Add the new Property_Attribute_Update_Units__c record to the list for bulk insertion

        propertyAttributesUnitsToInsert.add(newPropertyAttributeUpdateUnits);
      } else if (activityType == 'Release') {
        newPropertyAttributeUpdateUnits.Blocked_Unit_For__c = null;
        newPropertyAttributeUpdateUnits.pfxisvs__Blocked_For_Contact__c = null;  
        newPropertyAttributeUpdateUnits.Unit_Status__c = 'Available';
        newPropertyAttributeUpdateUnits.Current_Value__c = unitPrice;
        newPropertyAttributeUpdateUnits.New_Value__c = unitPrice;
        newPropertyAttributeUpdateUnits.Difference__c = 0;
        newPropertyAttributeUpdateUnits.pfxisvs__Lead__c = null;  
        // Add the new Property_Attribute_Update_Units__c record to the list for bulk insertion

        propertyAttributesUnitsToInsert.add(newPropertyAttributeUpdateUnits);
      }
    }
    // Insert the new PropertyAttribute__c records into the database
    if (!propertyAttributesUnitsToInsert.isEmpty()) {
      insert propertyAttributesUnitsToInsert;
    }
    // update the PropertyAttributeUpdate record into the database
    if (!pauToUpdate.isEmpty()) {
      update pauToUpdate;
    }
  }

    /**
   * @description finish method
   * @param bc Database.BatchableContext in finish method
   */
  public void finish(Database.BatchableContext bc) {
  }

}