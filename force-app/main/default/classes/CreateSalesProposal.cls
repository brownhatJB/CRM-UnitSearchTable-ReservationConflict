/**
 * @module            : Real_Estate_Module
 * @description       : Create Sales Proposal
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Unit Search
 * @last modified on  : 07-23-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class CreateSalesProposal {
  /**
   * @description get filter class
   * @return CreateOfferSalesProposalData returns filter class
   */
  @AuraEnabled(cacheable=true)
  public static CreateOfferSalesProposalData getFormData() {
    return new CreateOfferSalesProposalData();
  }

  /**
   * @description Method used to create sales proposal
   * @param createOfferSalesProposalData createOfferSalesProposalData is the wrapper class to create sales proposal an offer
   * @return result sales proposal id
   */
  @AuraEnabled
  public static String createProposalWithSelectedUnits(
    CreateOfferSalesProposalData createOfferSalesProposalData
  ) {
    String result = '';
    Set<Id> propertyIds = new Set<Id>();

    List<Units__c> selectedUnits = [
        SELECT Id, Name, Unit_Price__c, Properties__c
        FROM Units__c
        WHERE Id IN :createOfferSalesProposalData.selectedIds
        WITH SECURITY_ENFORCED
    ];

    for (Units__c unit : selectedUnits) {
        propertyIds.add(unit.Properties__c);
    }

    if (createOfferSalesProposalData.enqRecordId != null) {
        result = handleEnquiryFlow(createOfferSalesProposalData, propertyIds, selectedUnits);
    }

    if (createOfferSalesProposalData.opportunity != null) {
        result = handleOpportunityFlow(createOfferSalesProposalData, propertyIds, selectedUnits);
    }

    return result;
}

private static String handleEnquiryFlow(CreateOfferSalesProposalData createOfferSalesProposalData, Set<Id> propertyIds, List<Units__c> selectedUnits) {
    Enquiry__c enquiry = [
        SELECT Id, Account__c, Contact__c, Contact__r.Email
        FROM Enquiry__c
        WHERE Id = :createOfferSalesProposalData.enqRecordId
        WITH SECURITY_ENFORCED
    ];

    if (enquiry != null) {
        String decodedEnquiry = EncodingUtil.urlDecode(createOfferSalesProposalData.enquiry, 'UTF-8');
        List<Sales_Proposal__c> salesProposals = new List<Sales_Proposal__c>();

        for (Id propertyId : propertyIds) {
            Sales_Proposal__c newSalesProposal = new Sales_Proposal__c(
                Name__c = decodedEnquiry,
                Enquiry__c = createOfferSalesProposalData.enqRecordId,
                Valid_From__c = Date.today(),
                Valid_To__c = Date.today().addDays(7),
                Account__c = enquiry.Account__c,
                Contact__c = enquiry.Contact__c,
                Email__c = enquiry.Contact__r.Email,
                Properties__c = propertyId
            );
            salesProposals.add(newSalesProposal);
        }

        insert salesProposals;
        createSalesProposalUnits(salesProposals, selectedUnits);
        
        enquiry.Stage__c = 'Sales Proposal';
        update enquiry;

        if (salesProposals.size() > 1) {
            return createOfferSalesProposalData.enqRecordId;
        } else {
            return String.valueOf(salesProposals[0].Id);
        }
    }
    return '';
}

private static String handleOpportunityFlow(CreateOfferSalesProposalData createOfferSalesProposalData, Set<Id> propertyIds, List<Units__c> selectedUnits) {
    Opportunity opp = [
        SELECT Id, AccountId
        FROM Opportunity
        WHERE Id = :createOfferSalesProposalData.opportunity
        WITH SECURITY_ENFORCED
    ];

    if (opp != null) {
        List<Sales_Proposal__c> salesProposals = new List<Sales_Proposal__c>();

        for (Id propertyId : propertyIds) {
            Sales_Proposal__c newSalesProposal = new Sales_Proposal__c(
                Opportunity__c = createOfferSalesProposalData.opportunity,
                Valid_From__c = Date.today(),
                Valid_To__c = Date.today().addDays(7),
                Account__c = opp.AccountId,
                Properties__c = propertyId
            );
            salesProposals.add(newSalesProposal);
        }

        insert salesProposals;
        createSalesProposalUnits(salesProposals, selectedUnits);

        if (salesProposals.size() > 1) {
            return createOfferSalesProposalData.opportunity;
        } else {
            return String.valueOf(salesProposals[0].Id);
        }
    }
    return '';
}

private static void createSalesProposalUnits(List<Sales_Proposal__c> salesProposals, List<Units__c> selectedUnits) {
    Map<Id, Id> propertyIdSalesProposalIdMap = new Map<Id, Id>();

    for (Sales_Proposal__c salesProposal : salesProposals) {
        if (!propertyIdSalesProposalIdMap.containsKey(salesProposal.Properties__c)) {
            propertyIdSalesProposalIdMap.put(salesProposal.Properties__c, salesProposal.Id);
        }
    }

    List<Sales_Proposal_Unit__c> newSalesProposalUnits = new List<Sales_Proposal_Unit__c>();

    for (Units__c unit : selectedUnits) {
        Sales_Proposal_Unit__c newSalesProposalUnit = new Sales_Proposal_Unit__c(
            Existing_Unit__c = unit.Id,
            Name = unit.Name,
            Price__c = unit.Unit_Price__c,
            Properties__c = unit.Properties__c,
            Sales_Proposal__c = propertyIdSalesProposalIdMap.get(unit.Properties__c)
        );
        newSalesProposalUnits.add(newSalesProposalUnit);
    }

    insert newSalesProposalUnits;
}
}