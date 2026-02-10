# cordova-plugin-adservices

Cordova plugin for Apple AdServices attribution — retrieve keyword-level Apple Search Ads data (keywordId, campaignId, adGroupId, etc.).

## Installation

```bash
cordova plugin add cordova-plugin-adservices
```

## Usage

### Get Attribution Token (Recommended)

Retrieve the raw attribution token and send it to your backend for server-to-server attribution via Apple's API. This is Apple's recommended approach.

```javascript
AdServices.getAttributionToken(
  function (token) {
    console.log("AdServices token: " + token);
    // Send token to your backend, which calls Apple's API server-to-server
  },
  function (error) {
    console.error("AdServices Error: " + error);
  }
);
```

### Request Attribution Data (Client-Side)

All-in-one method that retrieves the token and calls Apple's attribution API directly from the device, returning the full attribution payload.

```javascript
AdServices.requestAttributionData(
  function (data) {
    console.log("Attribution data:", JSON.stringify(data));
    // data.attribution    - true/false
    // data.orgId          - Organization ID
    // data.campaignId     - Campaign ID
    // data.conversionType - "Download" or "Redownload"
    // data.keywordId      - Keyword ID (detailed only)
    // data.adGroupId      - Ad Group ID
    // data.countryOrRegion - e.g. "US"
    // data.adId           - Ad ID
    // data.clickDate      - Click date (detailed only)
  },
  function (error) {
    console.error("AdServices Error: " + error);
  }
);
```

## iOS Version Requirement

AdServices requires **iOS 14.3+**. The `AdServices.framework` is weakly linked, so the plugin is safe to include in apps that support older iOS versions — calls will return an error on iOS < 14.3.

## Standard vs Detailed Attribution

The attribution payload returned by Apple depends on whether the user has opted in via App Tracking Transparency (ATT):

- **Standard payload** (no ATT consent): Includes `attribution`, `orgId`, `campaignId`, `conversionType`, `countryOrRegion`, and `adGroupId`.
- **Detailed payload** (ATT consent granted): Additionally includes `keywordId`, `adId`, and `clickDate`.

## Token Notes

- The attribution token expires after **24 hours**. Use it promptly.
- The plugin does not cache tokens — each call generates a fresh one.
- Token generation may fail if the app was not installed from an ad tap.
