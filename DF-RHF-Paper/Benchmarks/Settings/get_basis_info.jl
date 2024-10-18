function get_basis_names(basis_id)
    lower_basis_id = lowercase(basis_id)
    if lower_basis_id == "cc-pvdz-ri"
        return "cc-pVDZ", "cc-pVDZ-RIFIT"
    elseif lower_basis_id == "cc-pvDz-jk"
        return "cc-pVDZ", "cc-pVDZ-JKFIT"
    end
    error("basis_id not found: $basis_id")

end