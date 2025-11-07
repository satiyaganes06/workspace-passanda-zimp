***************************************
zDefend Flutter SDK Showcase Sample App
***************************************

Overview
========

This is a zDefend SDK sample app for Flutter. Its purpose is to demonstrate the main zDefend SDK features, including the following:

* Device status updates

* Linked functions

* Tracking IDs

* Processing of debug information

Requirements
============

Building and running this sample app requires the following:

* Access to zConsole that has the zDefend module

* Java Runtime Environment

* Flutter with Android and iOS support

* Android device or emulator

* iOS device or simulator

For more specific information on the zDefend SDK requirements, refer to the "zDefend SDK Developer's Guide".

Building and Running the Sample App
===================================

1. Configure the sample app in zConsole:

   a) Create the app activations:

      * If your zDefend SDK package does not have pre-embedded license keys and bundle IDs, create two app activations with the following bundle IDs:

        * For the Android app: "com.zimperium.zdefend_showcase_sample"

        * For the iOS app: "com.zimperium.zdefendxShowcaseExample"

        Once you have the app activations, save their license keys in a text editor or file for future reference.

      * If your zDefend SDK package has pre-embedded license keys and bundle IDs, create two app activations with the bundle IDs you supplied to the package request form and also make sure you select the "Enable Dev Mode" check box in the app activation settings. This allows running a protected app whose actual bundle ID does not match the one embedded in zDefend SDK, which is the case with this sample app.

   b) Configure policies for the two apps according to your needs.

      Note: The sample app uses a linked function associated with the label "LINKED FUNCTION". If you want to test this linked function, configure one or several threats in your policy to trigger this label.

   For information on creating app activations, license keys, and policies in zConsole, see the "zDefend Console User Guide" in the zConsole documentation set.

2. If your zDefend SDK package does not have pre-embedded license keys and bundle IDs, manually embed the license keys and bundle IDs into the zDefend Flutter SDK:

   a) Create a new directory anywhere on your computer.

   b) Copy the following files from the zDefend SDK package to the new directory you just created:

      * "config_sdk_«version».jar"

        If you do not have this file in your package, it means your zDefend SDK already has the license keys and bundle IDs embedded in the code and you can skip this manual embedding process.

      * "zdefend-flutter-sdk-«version and date».zip" (located in the "flutter" directory)

   c) For convenience, rename the "zdefend-flutter-sdk-«version and date».zip" file to "zdefend-flutter-sdk.zip".

   d) In the directory, execute the following command:

      java -jar config_sdk_«version».jar \
      -s zdefend-flutter-sdk.zip \
      -ka «Android app's license key» \
      -ki «iOS app's license key» \
      -ba com.zimperium.zdefend_showcase_sample \
      -bi com.zimperium.zdefendxShowcaseExample \
      -v

      Note: The two license keys must be the ones you saved in step 1a.

      If the process is successfully completed, you should see a new file "zdefend-flutter-sdk.embed.zip" in the directory. This is the configured copy of the original ZIP file, which now contains both license keys and bundle IDs.

3. Add zDefend SDK to the sample app:

   a) Create a new empty directory "zdefend-flutter-sdk" so that it is parallel to the directory where the sample app is extracted.

      For example, if you extracted the sample app in the directory "/Users/test/flutter_zdefend_showcase_sample", then you must create the new directory at "/Users/test/zdefend-flutter-sdk".

   b) Extract contents of the "zdefend-flutter-sdk.embed.zip" archive into the "zdefend-flutter-sdk" directory.

   c) Ensure the zDefend SDK plugin is correctly referenced:

      * Open the app's "pubspec.yaml" file, locate the "zdefend_flutter:" entry, and verify its path correctly points to the "zdefend-flutter-sdk" directory.

        By default, the path is "../zdefend-flutter-sdk", which should be correct if you followed step 3a exactly.

      * Open the "android/app/build.gradle" file, locate the "dependencies" section, and verify the "implementation files" entry correctly points to the "zdefend.aar" file.

        By default, the path is "../../../zdefend-flutter-sdk/android/zdefend.aar", which should be correct if you followed step 3a exactly.

   d) To set up the project dependencies, navigate to the sample app's root directory and execute the following command:

      flutter pub get

4. To build and run the app using Flutter, execute the following command in the sample app's root directory:

   flutter run -d «device»

   where «device» is the ID of the device where you want to run the sample app.

Additional Information
======================

For more information on zDefend SDK, refer to the official documentation here:

https://devportal.zimperium.com/doc/en/zdefend/
