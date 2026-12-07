import QtQuick
import JASP
import JASP.Controls

Form
{
    info: qsTr("Fit a many-facet rating scale model by marginal maximum likelihood. Each row represents one rating. All facets share the same category thresholds.")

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
            name: "facets"
            title: qsTr("Facets")
            info: qsTr("Select one or more facets, such as rater or criterion. Higher facet measures correspond to lower expected ratings.")
            allowedColumns: ["nominal", "ordinal", "scale"]
        }
        AssignedVariablesList
        {
            name: "score"
            title: qsTr("Rating")
            info: qsTr("Integer rating for each observation. Ordinal category labels must give their numeric scores.")
            singleVariable: true
            allowedColumns: ["scale", "ordinal"]
        }
    }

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
