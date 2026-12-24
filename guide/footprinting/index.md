## Footprinting the application

Start the backend, enter the URL on the home screen, and confirm Health Check.

The app talks to a REST API. Request and response bodies that carry banking data use an `enc_data` field rather than plain JSON.

Useful places to start:

* Home screen API URL and health check
* Login and signup
* Dashboard tiles
* Currency Rates WebView
* Custom URL scheme `dvbaios://` on the Swift iOS client
* Custom URL schemes `dvbamac://` and `dvbhybrid://` on the hybrid hosts
* Custom URL scheme `dvbamac://` on the Mac client

See the following pages for the response envelope and the crypto design.
