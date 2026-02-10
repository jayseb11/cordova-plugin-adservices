var exec = require('cordova/exec');

var AdServices = {
    /**
     * Get the AdServices attribution token (iOS 14.3+)
     * The token can be sent to your backend for server-to-server attribution via Apple's API.
     * Note: The token expires after 24 hours.
     * @param {function} success - Success callback with token string
     * @param {function} error - Error callback with error message
     */
    getAttributionToken: function(success, error) {
        exec(success, error, 'AdServicesPlugin', 'getAttributionToken', []);
    },

    /**
     * Request full attribution data from Apple's AdServices API (iOS 14.3+)
     * Retrieves the token and calls Apple's attribution API client-side.
     * Returns a JSON object with attribution fields such as keywordId, campaignId, adGroupId, etc.
     * @param {function} success - Success callback with attribution data object
     * @param {function} error - Error callback with error message
     */
    requestAttributionData: function(success, error) {
        exec(success, error, 'AdServicesPlugin', 'requestAttributionData', []);
    }
};

module.exports = AdServices;
