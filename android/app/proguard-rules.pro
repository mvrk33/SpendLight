# The native part of the receipt reader makes these objects by their names, which
# nothing in the code shows. Without them the first shared receipt ends the app.
-keep class ai.onnxruntime.** { *; }
