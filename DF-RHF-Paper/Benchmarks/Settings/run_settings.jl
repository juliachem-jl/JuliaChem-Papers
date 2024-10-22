function get_settings(settings_id)
    if settings_id == "DF_RHF_screenedCPU_1_rank"
        return DF_RHF_screenedCPU_1_rank()
    elseif settings_id == "RHF_staticCPU_1_rank"
        return RHF_staticCPU_1_rank()
    elseif settings_id == "RHF_dynamicCPU_1_rank"
        return RHF_dynamicCPU_1_rank()
    elseif settings_id == "DF_RHF_screenedCPU_as_guess_1_rank"
        return DF_RHF_screenedCPU_as_guess_1_rank()
    elseif settings_id == "DF_RHF_denseCPU_1_rank"
        return DF_RHF_denseCPU_1_rank()
    else
        println("Error: settings_id not recognized")
        return
    end
end

function DF_RHF_screenedCPU_1_rank()
    scf_keywords = Dict{String,Any}()
    scf_keywords["scf_type"] = "df"
    scf_keywords["guess"] = "hcore"
    scf_keywords["dele"] = 1E-5
    scf_keywords["rmsd"] = 1E-5
    scf_keywords["df_sigma"] = 1E-6
    scf_keywords["load"] = "static"
    scf_keywords["contraction_mode"] = "screened"
    scf_keywords["niter"] = 50
    scf_keywords["df_exchange_n_blocks"] = 10
    return scf_keywords
end

function DF_RHF_screenedCPU_as_guess_1_rank()
    scf_keywords = DF_RHF_screenedCPU_1_rank()
    scf_keywords["guess"] = "df"
    scf_keywords["df_dele"] = 1E-3
    scf_keywords["df_rmsd"] = 1E-3
    return scf_keywords
end

function DF_RHF_denseCPU_1_rank()
    scf_keywords = DF_RHF_screenedCPU_1_rank()
    scf_keywords["contraction_mode"] = "dense"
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

