function get_settings(settings_id)
    if settings_id == "DF_RHF_screenedCPU_1_rank"
        return DF_RHF_screenedCPU_1_rank()
    elseif settings_id == "DF_RHF_screenedCPU_2_rank"
        return DF_RHF_screenedCPU_2_rank()
    elseif settings_id == "DF_RHF_screenedCPU_3_rank"
        return DF_RHF_screenedCPU_3_rank()
    elseif settings_id == "DF_RHF_screenedCPU_4_rank"
        return DF_RHF_screenedCPU_4_rank()
    elseif settings_id == "RHF_staticCPU_1_rank"
        return RHF_staticCPU_1_rank()
    elseif settings_id == "RHF_dynamicCPU_1_rank"
        return RHF_dynamicCPU_1_rank()
    elseif settings_id == "DF_RHF_screenedCPU_as_guess_1_rank"
        return DF_RHF_screenedCPU_as_guess_1_rank()
    elseif settings_id == "DF_RHF_denseCPU_1_rank"
        return DF_RHF_denseCPU_1_rank()
    elseif settings_id == "DF_RHF_adaptive_GPU_1_rank_1GPU"
        return DF_RHF_adaptive_GPU_1_rank_1GPU()
    elseif settings_id == "DF_RHF_adaptive_GPU_1_rank_2GPU"
        return DF_RHF_adaptive_GPU_1_rank_2GPU()
    elseif settings_id == "DF_RHF_adaptive_GPU_1_rank_3GPU"
        return DF_RHF_adaptive_GPU_1_rank_3GPU()
    elseif settings_id == "DF_RHF_adaptive_GPU_1_rank_4GPU"
        return DF_RHF_adaptive_GPU_1_rank_4GPU()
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

function DF_RHF_screenedCPU_2_rank()
    scf_keywords = DF_RHF_screenedCPU_1_rank()
    return scf_keywords
end

function DF_RHF_screenedCPU_3_rank()
    scf_keywords = DF_RHF_screenedCPU_1_rank()
    return scf_keywords
end

function DF_RHF_screenedCPU_4_rank()
    scf_keywords = DF_RHF_screenedCPU_1_rank()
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

function DF_RHF_adaptive_GPU_1_rank_1GPU()
    scf_keywords = Dict{String,Any}()
    scf_keywords["scf_type"] = "df"
    scf_keywords["guess"] = "hcore"
    scf_keywords["dele"] = 1E-5
    scf_keywords["rmsd"] = 1E-5
    scf_keywords["df_sigma"] = 1E-6
    scf_keywords["load"] = "static"
    scf_keywords["contraction_mode"] = "GPU"
    scf_keywords["niter"] = 50
    scf_keywords["df_exchange_n_blocks"] = 0
    scf_keywords["df_screen_exchange"] = false
    # #GPU algorithm specific
    scf_keywords["df_force_dense"] = false
    scf_keywords["df_use_adaptive"] = true
    scf_keywords["num_devices"] = 1
    scf_keywords["df_K_sym_type"] = "square"
    return scf_keywords
end

function DF_RHF_adaptive_GPU_1_rank_2GPU()
    scf_keywords = DF_RHF_adaptive_GPU_1_rank_1GPU()
    scf_keywords["num_devices"] = 2
    return scf_keywords
end

function DF_RHF_adaptive_GPU_1_rank_3GPU()
    scf_keywords = DF_RHF_adaptive_GPU_1_rank_1GPU()
    scf_keywords["num_devices"] = 3
    return scf_keywords
end

function DF_RHF_adaptive_GPU_1_rank_4GPU()
    scf_keywords = DF_RHF_adaptive_GPU_1_rank_1GPU()
    scf_keywords["num_devices"] = 4
    return scf_keywords
end