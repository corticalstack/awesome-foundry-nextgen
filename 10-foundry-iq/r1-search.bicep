// ============================================================================
// Foundry IQ - Microsoft Retriever 1 search service (lab 10-06)
// Microsoft Retriever 1 is only available in some regions and needs the
// "standard" knowledge retrieval plan. The lab-10 search service (Sweden
// Central, free plan) cannot host it, so this adds a second, small service.
// ============================================================================
targetScope = 'resourceGroup'

@description('Region with Microsoft Retriever 1 support. Check the Azure AI Search region support table.')
param searchLocation string = 'northeurope'

param deployerPrincipalId string

@description('Principal id of the iq-project managed identity, which reads the knowledge base over MCP.')
param projectPrincipalId string

var suffix = substring(uniqueString(subscription().subscriptionId, resourceGroup().id), 0, 6)
var searchName = 'iq-r1-${suffix}'

resource search 'Microsoft.Search/searchServices@2026-11-01' = {
  name: searchName
  location: searchLocation
  sku: { name: 'basic' }
  properties: {
    hostingMode: 'default'
    publicNetworkAccess: 'enabled'
    knowledgeRetrieval: 'standard'
    authOptions: {
      aadOrApiKey: { aadAuthFailureMode: 'http401WithBearerChallenge' }
    }
  }
}

// Search Index Data Contributor: the notebook loads and queries the index
resource deployerDataContributor 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(search.id, deployerPrincipalId, 'SearchIndexDataContributor')
  scope: search
  properties: {
    principalId: deployerPrincipalId
    principalType: 'User'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '8ebe5a00-799e-43f5-93ac-243d3dce84a7')
  }
}

// Search Service Contributor: the notebook creates the index, knowledge source and knowledge base
resource deployerServiceContributor 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(search.id, deployerPrincipalId, 'SearchServiceContributor')
  scope: search
  properties: {
    principalId: deployerPrincipalId
    principalType: 'User'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '7ca78c08-252a-4471-8644-bb5ff32d4ba0')
  }
}

// Search Index Data Reader: the project identity calls the knowledge base MCP endpoint
resource projectDataReader 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(search.id, projectPrincipalId, 'SearchIndexDataReader')
  scope: search
  properties: {
    principalId: projectPrincipalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '1407120a-92aa-4202-b7e9-c0e197c71c8f')
  }
}

output searchName string = search.name
output searchEndpoint string = 'https://${search.name}.search.windows.net'
