--- a/lib/provision/androidlibrary.d
+++ b/lib/provision/androidlibrary.d
@@ -390,8 +390,10 @@
     pragma(LDC_intrinsic, "llvm.returnaddress")
     ubyte* return_address(int);
 
-    import core.sys.windows.stacktrace;
+    version (Windows) {
+        import core.sys.windows.stacktrace;
+    }
     pragma(inline, true) AndroidLibrary rootLibrary(ubyte* address = return_address(0)) {
         assert(address != null);
         return memoryOwner(cast(size_t) address);
