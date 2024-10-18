function settings(settings_id)
    if settings_id == "DF_RHF_screenedCPU_1_rank"
        return DF_RHF_screenedCPU_1_rank()
    elseif settings_id == "RHF_staticCPU_1_rank"
        return RHF_staticCPU_1_rank()
    elseif settings_id == "RHF_dynamicCPU_1_rank"
        return RHF_dynamicCPU_1_rank()
    end
end

function DF_RHF_screenedCPU_1_rank()
    scf_keywords = Dict{String,Any}()
    scf_keywords["scf_type"] = "df"
    scf_keywords["guess"] = "hcore"
    scf_keywords["df_dele"] = 1E-5
    scf_keywords["df_rmsd"] = 1E-5
    scf_keywords["dele"] = 1E-5
    scf_keywords["rmsd"] = 1E-5
    scf_keywords["load"] = "static"
    scf_keywords["contraction_mode"] = "screened"
    scf_keywords["niter"] = 50
    return scf_keywords
end

function RHF_staticCPU_1_rank()
    scf_keywords = Dict{String,Any}()
    scf_keywords["scf_type"] = "rhf"
    scf_keywords["guess"] = "hcore"
    scf_keywords["load"] = "static"
    scf_keywords["dele"] = 1E-5
    scf_keywords["rmsd"] = 1E-5
    scf_keywords["niter"] = 50
    return scf_keywords
end

function RHF_dynamicCPU_1_rank()
    scf_keywords = RHF_staticCPU_1_rank()
    scf_keywords["load"] = "dynamic"
    return scf_keywords
end

