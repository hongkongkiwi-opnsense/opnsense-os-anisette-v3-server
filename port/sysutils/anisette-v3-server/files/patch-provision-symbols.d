--- a/lib/provision/symbols.d
+++ b/lib/provision/symbols.d
@@ -14,6 +14,10 @@
 import provision.compat.general;
 import provision.compat.windows;
 import provision.compat.macos;
-import provision.compat.linux;
+version (linux) {
+    import provision.compat.linux;
+} else version (FreeBSD) {
+    import provision.compat.freebsd;
+}
 
 __gshared:
