// This file can be replaced during build by using the `fileReplacements` array.
// `ng build` replaces `environment.ts` with `environment.prod.ts`.
// The list of file replacements can be found in `angular.json`.

export const environment = {
  production: false,
  serverUrl: "http://localhost:3000/api",
  socketUrl: "http://localhost:3000/",
  // serverUrl:
    // "http://ec2-35-183-52-99.ca-central-1.compute.amazonaws.com:3000/api",
  // socketUrl: "http:/ec2-35-183-52-99.ca-central-1.compute.amazonaws.com:3000/",
  firebaseConfig: {
    apiKey: "AIzaSyD87xmsl5sPIUY1TwYvLkcUXAC_olFfMFg",
    authDomain: "projet3-backup.firebaseapp.com",
    projectId: "projet3-backup",
    storageBucket: "projet3-backup.firebasestorage.app",
    messagingSenderId: "950539880219",
    appId: "1:950539880219:web:1c9aad180b81a715f535be",
    measurementId: "G-97539008QY",
  },
  // firebaseConfig: {
  //   apiKey: "AIzaSyD87xmsl5sPIUY1TwYvLkcUXAC_olFfMFg",
  //   authDomain: "projet3-backup.firebaseapp.com",
  //   projectId: "projet3-backup",
  //   storageBucket: "projet3-backup.firebasestorage.app",
  //   messagingSenderId: "950539880219",
  //   appId: "1:950539880219:web:1c9aad180b81a715f535be",
  //   measurementId: "G-97539008QY"
  // },
};

/*
 * For easier debugging in development mode, you can import the following file
 * to ignore zone related error stack frames such as `zone.run`, `zoneDelegate.invokeTask`.
 *
 * This import should be commented out in production mode because it will have a negative impact
 * on performance if an error is thrown.
 */
// import 'zone.js/plugins/zone-error';  // Included with Angular CLI.
