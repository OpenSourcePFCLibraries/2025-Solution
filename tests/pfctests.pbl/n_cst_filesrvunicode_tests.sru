//objectcomments Unit tests for the Unicode file service's of_DirectoryExists (#201; no database needed)
forward
global type n_cst_filesrvunicode_tests from testcase
end type
end forward

global type n_cst_filesrvunicode_tests from testcase
event test_directory_exists ( )
event test_pinned_directory_exists ( )
event test_missing_or_file ( )
end type
global n_cst_filesrvunicode_tests n_cst_filesrvunicode_tests

type prototypes
Function ulong GetFileAttributesW (string filename) library "KERNEL32.DLL"
Function boolean SetFileAttributesW (string filename, ulong attrib) library "KERNEL32.DLL"
end prototypes

type variables
// FILE_ATTRIBUTE_DIRECTORY and FILE_ATTRIBUTE_PINNED, which OneDrive sets on folders
// kept on the device
constant ulong	DIRECTORY = 16
constant ulong	PINNED = 524288

n_cst_filesrvunicode	inv_file
string	is_dir
end variables

forward prototypes
protected function string of_tempdirectory ()
end prototypes

protected function string of_tempdirectory ();// A new folder for this test under %TEMP%
ContextKeyword	lcxk_env
string	ls_temp[]

GetContextService("Keyword", lcxk_env)
lcxk_env.GetContextKeywords("TEMP", ls_temp)
If UpperBound(ls_temp) < 1 Then Return ""
Return ls_temp[1] + "\pfctest_direxists_" + String(Cpu())
end function

event setup;call super::setup;inv_file = Create n_cst_filesrvunicode
is_dir = of_TempDirectory()
assertTrue("%TEMP% is known", is_dir <> "")
assertEquals("folder created", 1, inv_file.of_CreateDirectory(is_dir))
end event

event teardown;call super::teardown;// Clear the pinned attribute first, so the folder can be removed
SetFileAttributesW(is_dir, DIRECTORY)
inv_file.of_RemoveDirectory(is_dir)
Destroy inv_file
end event

event test_directory_exists();// An ordinary folder
assertTrue("folder exists", inv_file.of_DirectoryExists(is_dir))
end event

event test_pinned_directory_exists();// A folder with an attribute of 0x80000 or more, as OneDrive sets them; the old
// test, Mod(Integer(attributes / 16), 2), overflowed and returned False
assertTrue("folder pinned", SetFileAttributesW(is_dir, PINNED))
assertTrue("attributes over 0x80000", GetFileAttributesW(is_dir) >= PINNED + DIRECTORY)
assertTrue("pinned folder exists", inv_file.of_DirectoryExists(is_dir))
end event

event test_missing_or_file();// A path that doesn't exist, and a file, aren't directories
integer	li_file
string	ls_file

assertFalse("missing folder", inv_file.of_DirectoryExists(is_dir + "\missing"))

ls_file = is_dir + "\file.txt"
li_file = FileOpen(ls_file, LineMode!, Write!, LockWrite!, Replace!)
assertTrue("file created", li_file > 0)
FileWrite(li_file, "test")
FileClose(li_file)
assertFalse("a file", inv_file.of_DirectoryExists(ls_file))
FileDelete(ls_file)
end event

on n_cst_filesrvunicode_tests.create
call super::create
end on

on n_cst_filesrvunicode_tests.destroy
call super::destroy
end on
