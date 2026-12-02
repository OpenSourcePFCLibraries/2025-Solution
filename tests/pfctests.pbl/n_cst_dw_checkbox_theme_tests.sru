//objectcomments Unit tests: PFC DataWindow checkboxes draw correctly under UI themes (#203; no database needed)
forward
global type n_cst_dw_checkbox_theme_tests from testcase
end type
end forward

global type n_cst_dw_checkbox_theme_tests from testcase
event test_pfc_checkboxes_flat_and_scaled ( )
end type
global n_cst_dw_checkbox_theme_tests n_cst_dw_checkbox_theme_tests

forward prototypes
protected subroutine of_checkcheckbox (string as_dataobject, string as_column)
end prototypes

protected subroutine of_checkcheckbox (string as_dataobject, string as_column);// The checkbox column as_column of as_dataobject has 3D Look off and Scale on.
// With 3D Look on and Scale off, a UI theme draws the box above its text and
// clips the text.
datastore	lds

lds = Create datastore
lds.DataObject = as_dataobject
assertEquals(as_dataobject + "." + as_column + " is a checkbox", "checkbox", Lower(lds.Describe(as_column + ".Edit.Style")))
assertEquals(as_dataobject + "." + as_column + " 3D Look", "no", Lower(lds.Describe(as_column + ".CheckBox.ThreeD")))
assertEquals(as_dataobject + "." + as_column + " Scale", "yes", Lower(lds.Describe(as_column + ".CheckBox.Scale")))
Destroy lds
end subroutine

event test_pfc_checkboxes_flat_and_scaled();// Every checkbox column in the PFC libraries' DataWindows
of_CheckCheckbox("d_dwsrv_grid_ui", "column_visible")
of_CheckCheckbox("d_sortdragdrop", "sort_order")
of_CheckCheckbox("d_sortmulti", "sort_order")
of_CheckCheckbox("d_dwproperty_services", "serviceenabled")
of_CheckCheckbox("d_dwproperty_srvcal", "register")
of_CheckCheckbox("d_dwproperty_srvresize", "register")
of_CheckCheckbox("d_toolbars", "toolbarvisible")
end event

on n_cst_dw_checkbox_theme_tests.create
call super::create
end on

on n_cst_dw_checkbox_theme_tests.destroy
call super::destroy
end on
