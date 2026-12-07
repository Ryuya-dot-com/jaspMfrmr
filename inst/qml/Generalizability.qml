import QtQuick
import JASP
import JASP.Controls

Form
{
    info: qsTr("Compare two scoring plans on observed ratings. Persons are the objects of measurement, raters and tasks are random facets, and the selected rubric criteria are fixed.")
    RadioButtonGroup
    {
        name: "layout"
        title: qsTr("Rating format")
        RadioButton { id: wide; value: "wide"; label: qsTr("One column per criterion"); checked: true }
        RadioButton { value: "long"; label: qsTr("One rating column") }
    }
    VariablesForm
    {
        AvailableVariablesList { name: "allVariables" }
        AssignedVariablesList { name: "person"; title: qsTr("Person ID"); singleVariable: true; allowedColumns: ["nominal", "ordinal", "scale"] }
        AssignedVariablesList { name: "rater"; title: qsTr("Rater ID"); singleVariable: true; allowedColumns: ["nominal", "ordinal", "scale"] }
        AssignedVariablesList { name: "task"; title: qsTr("Task ID"); singleVariable: true; allowedColumns: ["nominal", "ordinal", "scale"] }
        AssignedVariablesList { name: "responseId"; title: qsTr("Performance ID (optional)"); singleVariable: true; allowedColumns: ["nominal", "ordinal", "scale"]; info: qsTr("Distinguishes repeated performances when matching long-format criteria within a person, rater and task.") }
        AssignedVariablesList { name: "criteria"; title: qsTr("Fixed criterion score columns"); visible: wide.checked; allowedColumns: ["ordinal", "scale"] }
        AssignedVariablesList { name: "criterion"; title: qsTr("Fixed criterion ID"); visible: !wide.checked; singleVariable: true; allowedColumns: ["nominal", "ordinal", "scale"] }
        AssignedVariablesList { name: "score"; title: qsTr("Rating"); visible: !wide.checked; singleVariable: true; allowedColumns: ["ordinal", "scale"] }
    }
    CheckBox { name: "showAssignment"; label: qsTr("Show scoring sheet and rater overlap") }
    RadioButtonGroup
    {
        name: "design"
        title: qsTr("Rater assignment")
        RadioButton { value: "crossed"; label: qsTr("Raters crossed with tasks"); checked: true }
        RadioButton { id: nested; value: "nested"; label: qsTr("Raters nested within tasks (separate pools per task)") }
    }
    CheckBox
    {
        name: "customWeights"
        label: qsTr("Specify fixed criterion weights")
        info: qsTr("The default composite is the equal-weight average. Supplied weights are used as entered; their sum determines the composite score scale.")
        TextArea { name: "weightCells"; title: qsTr("Paste two columns with headers Criterion and Weight"); useTabAsSpaces: false }
    }
    Group
    {
        title: qsTr("D-study plans (per person)")
        columns: 2
        IntegerField { name: "ratersA"; label: nested.checked ? qsTr("Plan A: raters per task") : qsTr("Plan A: total raters"); defaultValue: 2; min: 1 }
        IntegerField { name: "tasksA"; label: qsTr("Tasks"); defaultValue: 1; min: 1 }
        IntegerField { name: "ratersB"; label: nested.checked ? qsTr("Plan B: raters per task") : qsTr("Plan B: total raters"); defaultValue: 1; min: 1 }
        IntegerField { name: "tasksB"; label: qsTr("Tasks"); defaultValue: 2; min: 1 }
    }
    Group
    {
        title: qsTr("Plots")
        CheckBox { name: "variancePlot"; label: qsTr("G-study variance components"); checked: true }
        CheckBox { name: "planPlot"; label: qsTr("D-study plan comparison"); checked: true }
    }
}
