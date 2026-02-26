using DeferredAcceptanceUCLEconMSc
using Test

@testset "DeferredAcceptanceUCLEconMSc.jl" begin

    # ========================================== #
    # Test supervisor explicit preference feature #
    # ========================================== #

    # Shared student preferences (same for both testsets)
    dict_student_preferences = Dict{String, StudentPreference}(
        "Alice" => StudentPreference(
            name       = "Alice",
            field      = "econometrics",
            subfields  = ["time_series", "causal_inference", "machine_learning"],
            supervisors = ["Sup_C", "Sup_B", "Sup_A"]
        ),
        "Bob" => StudentPreference(
            name       = "Bob",
            field      = "applied_micro",
            subfields  = ["development", "urban_economics", "industrial_organisation"],
            supervisors = ["Sup_C", "Sup_A", "Sup_B"]
        ),
        "Carol" => StudentPreference(
            name       = "Carol",
            field      = "applied_micro",
            subfields  = ["urban_economics", "development", "industrial_organisation"],
            supervisors = ["Sup_C", "Sup_A", "Sup_B"]
        ),
        "David" => StudentPreference(
            name       = "David",
            field      = "applied_micro",
            subfields  = ["industrial_organisation", "development", "urban_economics"],
            supervisors = ["Sup_A", "Sup_C", "Sup_B"]
        ),
        "Eve" => StudentPreference(
            name       = "Eve",
            field      = "econometrics",
            subfields  = ["causal_inference", "time_series", "machine_learning"],
            supervisors = ["Sup_B", "Sup_C", "Sup_A"]
        ),
        "Frank" => StudentPreference(
            name       = "Frank",
            field      = "econometrics",
            subfields  = ["time_series", "machine_learning", "causal_inference"],
            supervisors = ["Sup_B", "Sup_A", "Sup_C"]
        )
    )

    dict_supervisor_loads = Dict{String, Int}(
        "Sup_A" => 2,
        "Sup_B" => 2,
        "Sup_C" => 2
    )

    @testset "Supervisor explicit preference over a student" begin

        # ======================================================= #
        # Sup_C ranks Alice explicitly; Alice beats Carol at Sup_C #
        # ======================================================= #

        dict_supervisor_preferences = Dict{String, SupervisorPreference}(
            "Sup_A" => SupervisorPreference(
                name      = "Sup_A",
                students  = String[],
                field     = "applied_micro",
                subfields = ["industrial_organisation", "development", "urban_economics"]
            ),
            "Sup_B" => SupervisorPreference(
                name      = "Sup_B",
                students  = String[],
                field     = "econometrics",
                subfields = ["causal_inference", "time_series", "machine_learning"]
            ),
            "Sup_C" => SupervisorPreference(
                name      = "Sup_C",
                students  = ["Alice"],
                field     = "applied_micro",
                subfields = ["development", "urban_economics", "industrial_organisation"]
            )
        )

        result = deferred_acceptance(
            dict_student_preferences,
            dict_supervisor_preferences,
            dict_supervisor_loads
        )

        @test result["Alice"].provisional_match == "Sup_C"
        @test result["Bob"].provisional_match   == "Sup_C"
        @test result["Carol"].provisional_match == "Sup_A"
        @test result["David"].provisional_match == "Sup_A"
        @test result["Eve"].provisional_match   == "Sup_B"
        @test result["Frank"].provisional_match == "Sup_B"

    end

    @testset "Counterfactual — no explicit preference" begin

        # ============================================================= #
        # Sup_C has no explicit student rankings; Alice is rejected by   #
        # subfield comparison, Frank is eventually displaced from Sup_B  #
        # ============================================================= #

        dict_supervisor_preferences = Dict{String, SupervisorPreference}(
            "Sup_A" => SupervisorPreference(
                name      = "Sup_A",
                students  = String[],
                field     = "applied_micro",
                subfields = ["industrial_organisation", "development", "urban_economics"]
            ),
            "Sup_B" => SupervisorPreference(
                name      = "Sup_B",
                students  = String[],
                field     = "econometrics",
                subfields = ["causal_inference", "time_series", "machine_learning"]
            ),
            "Sup_C" => SupervisorPreference(
                name      = "Sup_C",
                students  = String[],
                field     = "applied_micro",
                subfields = ["development", "urban_economics", "industrial_organisation"]
            )
        )

        result = deferred_acceptance(
            dict_student_preferences,
            dict_supervisor_preferences,
            dict_supervisor_loads
        )

        @test result["Alice"].provisional_match == "Sup_B"
        @test result["Bob"].provisional_match   == "Sup_C"
        @test result["Carol"].provisional_match == "Sup_C"
        @test result["David"].provisional_match == "Sup_A"
        @test result["Eve"].provisional_match   == "Sup_B"
        @test result["Frank"].provisional_match == "Sup_A"

    end

end
