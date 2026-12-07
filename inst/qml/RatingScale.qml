import QtQuick
import JASP
import JASP.Controls

Form
{
    info: qsTr("Inspect a scoring sheet and fit a many-facet rating scale model by marginal maximum likelihood. All criteria share the same category thresholds.")

    RadioButtonGroup
    {
        name: "layout"
        title: qsTr("Rating format")
        RadioButton { value: "long"; label: qsTr("One rating column"); checked: true }
        RadioButton { id: wide; value: "wide"; label: qsTr("One column per criterion") }
    }

    VariablesForm
    {
        AvailableVariablesList { name: "allVariables" }

        AssignedVariablesList
        {
            name: "person"
            title: qsTr("Person ID")
            info: qsTr("Identifies the person whose performance was rated.")
            singleVariable: true
            allowedColumns: ["nominal", "ordinal", "scale"]
        }
        AssignedVariablesList
        {
            name: "rater"
            title: qsTr("Rater ID (optional)")
            info: qsTr("Select the rater here to inspect overlap. The rater is included as a model facet.")
            singleVariable: true
            allowedColumns: ["nominal", "ordinal", "scale"]
        }
        AssignedVariablesList
        {
            name: "responseId"
            title: qsTr("Performance ID (optional)")
            info: qsTr("Identifies the same essay or recording within a person across raters. Used to count shared performances.")
            singleVariable: true
            allowedColumns: ["nominal", "ordinal", "scale"]
        }
        AssignedVariablesList
        {
            name: "facets"
            title: qsTr("Other facets")
            info: qsTr("Select additional facets such as task. For long data include the criterion here. Higher facet measures correspond to lower expected ratings.")
            allowedColumns: ["nominal", "ordinal", "scale"]
        }
        AssignedVariablesList
        {
            name: "score"
            visible: !wide.checked
            title: qsTr("Rating")
            info: qsTr("Integer rating for each observation. Ordinal category labels must give their numeric scores.")
            singleVariable: true
            allowedColumns: ["scale", "ordinal"]
        }
        AssignedVariablesList
        {
            name: "criteria"
            title: qsTr("Criterion score columns")
            info: qsTr("Select the integer rating columns. Each column name identifies a criterion. A blank cell is a missing rating.")
            visible: wide.checked
            allowedColumns: ["scale", "ordinal"]
        }
    }

    CheckBox { name: "showAssignment"; label: qsTr("Show scoring sheet and rater overlap"); visible: !wide.checked }
    CheckBox { name: "inspectOnly"; label: qsTr("Inspect assignments without fitting the model") }

    CheckBox
    {
        name: "specifyRange"
        label: qsTr("Specify possible rating range")
        info: qsTr("By default, the endpoints are the lowest and highest observed ratings. Enter the scoring rubric endpoints if either is absent.")
        IntegerField { name: "ratingMin"; label: qsTr("Minimum"); defaultValue: 0; negativeValues: true }
        IntegerField { name: "ratingMax"; label: qsTr("Maximum"); defaultValue: 4; negativeValues: true }
    }

    Group
    {
        title: qsTr("Plots")
        CheckBox { name: "wrightMap"; label: qsTr("Wright map"); info: qsTr("Show persons and facet levels on the common logit scale.") }
        CheckBox { name: "categoryCurves"; label: qsTr("Category probability curves"); info: qsTr("Show the model probability of each rating category across the latent scale.") }
    }
}
