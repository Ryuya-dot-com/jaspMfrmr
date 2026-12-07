import QtQuick
import JASP
import JASP.Controls

Form
{
    info: qsTr("Inspect a scoring sheet and fit a many-facet rating scale model by marginal maximum likelihood. All criteria share the same category thresholds.")

    DropDown
    {
        id: ratingFormat
        name: "layout"
        label: qsTr("Rating format")
        values: [
            { label: qsTr("One rating column"), value: "long" },
            { label: qsTr("One column per criterion"), value: "wide" }
        ]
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
            visible: ratingFormat.currentValue === "long"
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
            visible: ratingFormat.currentValue === "wide"
            allowedColumns: ["scale", "ordinal"]
        }
    }

    CheckBox { name: "showAssignment"; label: qsTr("Show scoring sheet and rater overlap"); visible: ratingFormat.currentValue === "long" }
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
        title: qsTr("Adjusted scores and rater comparisons")
        columns: 1
        CheckBox
        {
            name: "fairAverage"
            label: qsTr("Person fair averages")
            info: qsTr("Show the observed mean and Fair(M) on the original rating scale.")
            CheckBox
            {
                name: "commonPlan"
                label: qsTr("Score everyone on a common rating plan")
                DropDown
                {
                    id: planChoice
                    name: "planMode"
                    values: [
                        { label: qsTr("Equal weight to each distinct observed facet combination"), value: "observed" },
                        { label: qsTr("Specify combinations and weights"), value: "custom" }
                    ]
                }
                TextArea
                {
                    name: "planCells"
                    title: qsTr("Paste plan from a spreadsheet")
                    visible: planChoice.currentValue === "custom"
                    info: qsTr("Include a header for each model facet and optionally Weight. Paste tab-separated cells, with one row per combination.")
                    useTabAsSpaces: false
                }
            }
        }
        CheckBox
        {
            name: "compareRaters"
            label: qsTr("Compare rater or panel severity (A minus B)")
            info: qsTr("Assign a Rater ID above. Select raters for each side. Each rater has equal weight within their panel.")
            VariablesForm
            {
                AvailableVariablesList { name: "availableRaters"; title: qsTr("Raters"); source: [{ name: "rater", use: "levels" }] }
                AssignedVariablesList { name: "panelA"; title: qsTr("Panel A") }
                AssignedVariablesList { name: "panelB"; title: qsTr("Panel B") }
            }
        }
    }
    Group
    {
        title: qsTr("Plots")
        CheckBox { name: "wrightMap"; label: qsTr("Wright map"); info: qsTr("Show persons and facet levels on the common logit scale.") }
        CheckBox { name: "categoryCurves"; label: qsTr("Category probability curves"); info: qsTr("Show the model probability of each rating category across the latent scale.") }
        CheckBox
        {
            name: "residualPca"
            label: qsTr("Residual PCA (first contrast)")
            info: qsTr("Plot first-component loadings from correlations of person-averaged standardized residuals. A shared-person or variation problem can withhold an individual plot.")
            DropDown
            {
                name: "pcaGrouping"
                values: [
                    { label: qsTr("Each facet separately"), value: "facet" },
                    { label: qsTr("Joint rating contexts"), value: "overall" },
                    { label: qsTr("Both groupings"), value: "both" }
                ]
            }
        }
    }
}
