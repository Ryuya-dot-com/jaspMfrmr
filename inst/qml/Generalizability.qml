import QtQuick
import QtQuick.Layouts
import JASP
import JASP.Controls

Form
{
    info: qsTr("Compare two scoring plans on observed ratings. Persons are the objects of measurement, raters and tasks are random facets, and the selected rubric criteria are fixed.")
    DropDown
    {
        id: ratingFormat
        name: "layout"
        label: qsTr("Rating format")
        values: [
            { label: qsTr("One column per criterion"), value: "wide" },
            { label: qsTr("One rating column"), value: "long" }
        ]
    }
    VariablesForm
    {
        AvailableVariablesList { name: "allVariables" }
        AssignedVariablesList { name: "person"; title: qsTr("Person ID"); singleVariable: true; allowedColumns: ["nominal", "ordinal", "scale"] }
        AssignedVariablesList { name: "rater"; title: qsTr("Rater ID"); singleVariable: true; allowedColumns: ["nominal", "ordinal", "scale"] }
        AssignedVariablesList { name: "task"; title: qsTr("Task ID"); singleVariable: true; allowedColumns: ["nominal", "ordinal", "scale"] }
        AssignedVariablesList { name: "responseId"; title: qsTr("Essay or recording ID (optional)"); singleVariable: true; allowedColumns: ["nominal", "ordinal", "scale"]; info: qsTr("In long format, use the same ID for all criteria scored on one essay or recording. Use a different ID for a second response to the same task by the same person.") }
        AssignedVariablesList { name: "criteria"; title: qsTr("Fixed criterion score columns"); visible: ratingFormat.currentValue === "wide"; allowedColumns: ["ordinal", "scale"] }
        AssignedVariablesList { name: "criterion"; title: qsTr("Fixed criterion ID"); visible: ratingFormat.currentValue === "long"; singleVariable: true; allowedColumns: ["nominal", "ordinal", "scale"] }
        AssignedVariablesList { name: "score"; title: qsTr("Rating"); visible: ratingFormat.currentValue === "long"; singleVariable: true; allowedColumns: ["ordinal", "scale"] }
    }
    CheckBox
    {
        name: "overlapMap"
        label: qsTr("Rater overlap heatmap")
        DropDown
        {
            name: "overlapUnit"
            values: [
                { label: qsTr("Shared essays or recordings"), value: "performances" },
                { label: qsTr("Shared persons"), value: "persons" }
            ]
        }
    }
    CheckBox { name: "showAssignment"; label: qsTr("Show scoring sheet and rater overlap") }
    DropDown
    {
        id: raterDesign
        name: "design"
        fieldWidth: 145 * preferencesModel.uiScale
        label: qsTr("Same raters across tasks?")
        info: qsTr("Check the roster. If each task uses a separate pool, select nested even when rater numbers repeat.")
        values: [
            { label: qsTr("Yes, crossed"), value: "crossed" },
            { label: qsTr("No, nested by task"), value: "nested" }
        ]
    }
    CheckBox
    {
        id: weightChoice
        name: "customWeights"
        label: qsTr("Specify fixed criterion weights")
        info: qsTr("The default composite is the equal-weight average. Supplied weights are used as entered; their sum determines the composite score scale.")
    }
    TextArea
    {
        name: "weightCells"
        title: qsTr("Paste Criterion and Weight columns (tab-separated)")
        visible: weightChoice.checked
        Layout.columnSpan: 2
        Layout.fillWidth: true
        height: 145 * preferencesModel.uiScale
        useTabAsSpaces: false
    }
    Group
    {
        title: qsTr("D-study plans (per person)")
        columns: 2
        IntegerField { name: "ratersA"; label: raterDesign.currentValue === "nested" ? qsTr("Plan A: raters per task") : qsTr("Plan A: total raters"); defaultValue: 2; min: 1 }
        IntegerField { name: "tasksA"; label: qsTr("Tasks"); defaultValue: 1; min: 1 }
        IntegerField { name: "ratersB"; label: raterDesign.currentValue === "nested" ? qsTr("Plan B: raters per task") : qsTr("Plan B: total raters"); defaultValue: 1; min: 1 }
        IntegerField { name: "tasksB"; label: qsTr("Tasks"); defaultValue: 2; min: 1 }
    }
    CheckBox
    {
        name: "customProjection"
        label: qsTr("Explore task and rater counts")
        Group
        {
            title: qsTr("Tasks per person")
            columns: 3
            IntegerField { name: "taskFrom"; label: qsTr("From"); defaultValue: 1; min: 1 }
            IntegerField { name: "taskTo"; label: qsTr("To"); defaultValue: 6; min: 1 }
            IntegerField { name: "taskBy"; label: qsTr("Step"); defaultValue: 1; min: 1 }
        }
        Group
        {
            title: raterDesign.currentValue === "nested" ? qsTr("Raters per task") : qsTr("Total raters per person")
            columns: 3
            IntegerField { name: "raterFrom"; label: qsTr("From"); defaultValue: 1; min: 1 }
            IntegerField { name: "raterTo"; label: qsTr("To"); defaultValue: 3; min: 1 }
            IntegerField { name: "raterBy"; label: qsTr("Step"); defaultValue: 1; min: 1 }
        }
    }
    CheckBox
    {
        name: "showRScript"
        label: qsTr("Show R script")
        info: qsTr("Reproduce the fixed composite, variance components and scoring plans A and B in R.")
    }
    Group
    {
        title: qsTr("Plots")
        CheckBox
        {
            name: "variancePlot"
            label: qsTr("G-study variance components")
            checked: true
            info: qsTr("Include the variance plot in the G-study section below the plan comparison.")
        }
        CheckBox
        {
            name: "planPlot"
            label: qsTr("D-study plan comparison")
            checked: true
            CheckBox
            {
                name: "planGuide"
                label: qsTr("Show a reference line")
                DoubleField { name: "planTarget"; label: qsTr("Reference coefficient"); min: 0; max: 1; defaultValue: 0.8 }
            }
        }
    }
}
