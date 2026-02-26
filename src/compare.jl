# ================================================ #
# Compare counterparts on the basis of preferences #
# used in sort! ---------------------------------- #
# ================================================ #

# ============================= #
# compare subfields or students #
# ============================= #

# Implement comparisons of sub-fields.
function compare_subfields( subfield1::String, subfield2::String, preference::Union{SupervisorPreference, StudentPreference} )
    order_subfield1 = findfirst( x -> x == subfield1, preference.subfields )
    order_subfield1 = isnothing( order_subfield1 ) ? Inf : order_subfield1
    order_subfield2 = findfirst( x -> x == subfield2, preference.subfields )
    order_subfield2 = isnothing( order_subfield2 ) ? Inf : order_subfield2
    if order_subfield1 == order_subfield2
        return 0
    elseif order_subfield1 < order_subfield2
        return 1
    else
        return 2
    end
end

function compare_students( student1::String, student2::String, preference::SupervisorPreference )
    order_student1 = findfirst( x -> x == student1, preference.students )
    order_student1 = isnothing( order_student1 ) ? Inf : order_student1
    order_student2 = findfirst( x -> x == student2, preference.students )
    order_student2 = isnothing( order_student2 ) ? Inf : order_student2
    if order_student1 == order_student2
        return 0
    elseif order_student1 < order_student2
        return 1
    else
        return 2
    end
end

# ======================================== #
# compare counterparts based on sub-fields #
# ======================================== #

# Implement comparisons of counterparts, to be used with sort!
# See https://docs.julialang.org/en/v1/base/sort/#Sorting-Functions
# The compare method should return true if counterpart1 is preferred to counterpart2. 
function compare_on_subfields(
        counterpart1::T,
        counterpart2::T,
        preference::Union{StudentPreference, SupervisorPreference}
    ) where T <: Union{SupervisorPreference, StudentPreference}
    out = false
    @assert length( counterpart1.subfields ) == length( counterpart2.subfields )
    for ix ∈ 1:length( counterpart1.subfields )
        subfield1 = counterpart1.subfields[ix]
        subfield2 = counterpart2.subfields[ix]
        comparison = compare_subfields( subfield1, subfield2, preference )
        if comparison == 1
            out = true
            break
        elseif comparison == 2
            break
            # if comparison == 0, continue to the next subfield
        end
    end
    return out
end

# ================================= #
# supervisor comparison of students #
# ================================= #

function compare_students(
    student1::StudentPreference,
    student2::StudentPreference,
    preference::SupervisorPreference
    )
    name1 = student1.name
    name2 = student2.name
    comparison = compare_students( name1, name2, preference )
    if comparison == 1
        out = true
    elseif comparison == 2
        out = false
    else # comparison == 0, compare subfields
        out = compare_on_subfields( student1, student2, preference )
    end
    return out
end
