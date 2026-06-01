% Batch MOGA Experiments
% Runs 10 different configurations on ZDT1,2,3,4,6 and saves results
% ALL RUNS LIMITED TO 200,000 FUNCTION EVALUATIONS
% Uses existing mo_test_function.m for problem evaluation
% Uses external metric functions: calculateGD, calculateIGD, calculateSpacing, calculateSpread

close all;
clear all;
clc;

% Add current directory to path (to find metric functions and mo_test_function)
addpath(pwd);

% Create results folder if it doesn't exist
resultsFolder = 'results';
if ~isfolder(resultsFolder)
    mkdir(resultsFolder);
end

% Define path to Pareto front files
paretoFolder = 'ParetoFront';
if ~isfolder(paretoFolder)
    warning('ParetoFront folder not found in current directory. Creating it...');
    mkdir(paretoFolder);
end

% Define problems to test (must match names in mo_test_function.m)
problems = {'ZDT1', 'ZDT2', 'ZDT3', 'ZDT4', 'ZDT6'};

% Define configurations
configs = {
    % Config 1: defaults (D=10)
    struct('name', 'Config_01_Defaults_D10', 'D', 10, 'diversity', 'None', 'archive', false, 'archiveSize', 200, 'mutation', 'Bit-flip', 'selection', 'Roulette-Wheel', 'tourSize', 7),
    % Config 2: defaults (D=30)
    struct('name', 'Config_02_Defaults_D30', 'D', 30, 'diversity', 'None', 'archive', false, 'archiveSize', 200, 'mutation', 'Bit-flip', 'selection', 'Roulette-Wheel', 'tourSize', 7),
    % Config 3: grid niching (D=10)
    struct('name', 'Config_03_GridNiching_D10', 'D', 10, 'diversity', 'Grid Niching', 'archive', false, 'archiveSize', 200, 'mutation', 'Bit-flip', 'selection', 'Roulette-Wheel', 'tourSize', 7),
    % Config 4: grid niching (D=30)
    struct('name', 'Config_04_GridNiching_D30', 'D', 30, 'diversity', 'Grid Niching', 'archive', false, 'archiveSize', 200, 'mutation', 'Bit-flip', 'selection', 'Roulette-Wheel', 'tourSize', 7),
    % Config 5: grid niching + external archive (size=200) (D=10)
    struct('name', 'Config_05_GridNiching_Archive200_D10', 'D', 10, 'diversity', 'Grid Niching', 'archive', true, 'archiveSize', 200, 'mutation', 'Bit-flip', 'selection', 'Roulette-Wheel', 'tourSize', 7),
    % Config 6: grid niching + external archive (size=600) (D=30)
    struct('name', 'Config_06_GridNiching_Archive600_D30', 'D', 30, 'diversity', 'Grid Niching', 'archive', true, 'archiveSize', 600, 'mutation', 'Bit-flip', 'selection', 'Roulette-Wheel', 'tourSize', 7),
    % Config 7: grid niching + external archive (size=200) + Polynomial Mutation (D=10)
    struct('name', 'Config_07_GridNiching_Archive200_PolyMut_D10', 'D', 10, 'diversity', 'Grid Niching', 'archive', true, 'archiveSize', 200, 'mutation', 'Polynomial', 'selection', 'Roulette-Wheel', 'tourSize', 7),
    % Config 8: grid niching + external archive (size=600) + Polynomial Mutation (D=30)
    struct('name', 'Config_08_GridNiching_Archive600_PolyMut_D30', 'D', 30, 'diversity', 'Grid Niching', 'archive', true, 'archiveSize', 600, 'mutation', 'Polynomial', 'selection', 'Roulette-Wheel', 'tourSize', 7),
    % Config 9: grid niching + external archive (size=200) + Polynomial Mutation + tournament selection (D=10)
    struct('name', 'Config_09_GridNiching_Archive200_PolyMut_Tournament_D10', 'D', 10, 'diversity', 'Grid Niching', 'archive', true, 'archiveSize', 200, 'mutation', 'Polynomial', 'selection', 'Tournament', 'tourSize', 7),
    % Config 10: grid niching + external archive (size=600) + Polynomial Mutation + tournament selection (D=30)
    struct('name', 'Config_10_GridNiching_Archive600_PolyMut_Tournament_D30', 'D', 30, 'diversity', 'Grid Niching', 'archive', true, 'archiveSize', 600, 'mutation', 'Polynomial', 'selection', 'Tournament', 'tourSize', 7)
};

% Define consistent headers for CSV
headers = {'Timestamp', 'ConfigName', 'Problem', 'D', 'PopSize', 'MaxIter', ...
    'CrossoverMethod', 'PCrossover', 'MutationMethod', 'PMutation', 'NumBits', ...
    'SelectionType', 'SelectionMode', 'DiversityStrategy', 'Elitism', 'Archive', 'ArchiveSize', ...
    'NumSolutions', 'GD', 'IGD', 'HV', 'Spacing', 'Spread', 'ExecutionTime_sec', 'PlotFile', 'FunctionEvaluations'};

% Create or open results CSV file
resultsCSV = fullfile(resultsFolder, 'results.csv');

% Initialize empty results table
resultsTable = table();

% If existing file exists, load it
if isfile(resultsCSV)
    try
        resultsTable = readtable(resultsCSV, 'TextType', 'string');
        fprintf('Loaded existing results file with %d rows\n', height(resultsTable));
    catch
        fprintf('Could not read existing file. Creating new one.\n');
        resultsTable = table();
    end
end

% Run each configuration for each problem
numConfigs = length(configs);
totalRuns = numConfigs * length(problems);
runCounter = 0;

for configIdx = 1:numConfigs
    config = configs{configIdx};
    
    for probIdx = 1:length(problems)
        problem = problems{probIdx};
        runCounter = runCounter + 1;
        
        fprintf('\n========================================\n');
        fprintf('Run %d/%d: Config %d/%d - %s on %s\n', runCounter, totalRuns, configIdx, numConfigs, config.name, problem);
        fprintf('========================================\n');
        
        % Run MOGA with this configuration and problem
        [metrics, plotFileName] = runMOGAConfig(config, resultsFolder, problem, paretoFolder);
        
        % Create new row - ALL columns as consistent types (cells for strings)
        newRow = {char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), ...
            config.name, ...
            metrics.problemName, ...
            metrics.D, ...
            metrics.popSize, ...
            metrics.maxIter, ...
            metrics.crossoverMethod, ...
            metrics.pCrossover, ...
            metrics.mutationMethod, ...
            metrics.pMutation, ...
            metrics.numBits, ...
            metrics.selectionType, ...
            metrics.selectionMode, ...
            metrics.diversityStrategy, ...
            metrics.useElitism, ...
            metrics.useArchive, ...
            metrics.archiveSize, ...
            metrics.numSolutions, ...
            {metrics.gd}, ...        % Force cell
            {metrics.igd}, ...       % Force cell
            {metrics.hv}, ...        % Force cell
            {metrics.spacing}, ...   % Force cell
            {metrics.spread}, ...    % Force cell
            metrics.elapsedTime, ...
            {plotFileName}, ...      % Force cell
            metrics.functionEvaluations};
        
        % Convert to table
        newTableRow = cell2table(newRow, 'VariableNames', headers);
        
        % Append to results table
        if height(resultsTable) == 0
            resultsTable = newTableRow;
        else
            resultsTable = [resultsTable; newTableRow];
        end
        
        % Save results CSV after each run
        writetable(resultsTable, resultsCSV);
        fprintf('Results saved to %s\n', resultsCSV);
        
        % Brief pause between runs
        pause(1);
    end
end

fprintf('\n========================================\n');
fprintf('All configurations completed!\n');
fprintf('Total runs: %d\n', totalRuns);
fprintf('Results saved to: %s\n', resultsCSV);
fprintf('Plots saved to: %s\n', resultsFolder);
fprintf('========================================\n');

%% Helper function to run MOGA with a specific configuration and problem
function [metrics, plotFileName] = runMOGAConfig(config, resultsFolder, problemName, paretoFolder)
    
    global M  % For mo_test_function
    
    % Get problem bounds and parameters
    [Xmin, Xmax, M] = getProblemBounds(problemName, config.D);
    D = config.D;
    
    % Default parameters
    popSize = 10 * D;  % Population size based on dimension
    maxIter = 5000;  % Upper bound (will stop earlier due to FE limit)
    numBits = 30;
    pCrossover = 0.9;
    pMutation = 0.1;
    crossoverMethod = 'SinglePoint';
    
    % Maximum function evaluations (ASSIGNMENT REQUIREMENT)
    maxFE = 200000;
    
    % GA setup
    Num_Vars = D;
    Num_Obj = M;
    Range_Start = Xmin(1:Num_Vars);
    Range_End = Xmax(1:Num_Vars);
    Chromosome_Length = numBits * Num_Vars;
    CHROM_COLS = Chromosome_Length;
    OBJ_START = CHROM_COLS + 1;
    OBJ_END = CHROM_COLS + Num_Obj;
    RANK_COL = OBJ_END + 1;
    
    % Initialize populations
    Old_Pop = zeros(popSize, RANK_COL);
    New_Pop = zeros(popSize, RANK_COL);
    
    % Random population initialization
    fprintf('Initializing population (size=%d)...\n', popSize);
    for i = 1:popSize
        for j = 1:Chromosome_Length
            Old_Pop(i, j) = round(rand);
        end
    end
    
    % Evaluate initial population using mo_test_function
    FEcount = 0;
    for i = 1:popSize
        decoded = decodeChromosome(Old_Pop(i, 1:Chromosome_Length), numBits, Range_Start, Range_End);
        objvals = mo_test_function(decoded, problemName);
        Old_Pop(i, OBJ_START:OBJ_END) = objvals;
        FEcount = FEcount + 1;
    end
    
    fprintf('Initial evaluation complete. FEs: %d / %d\n', FEcount, maxFE);
    
    % Main GA loop - STOP at maxFE (200,000)
    fprintf('Running GA iterations (max %d FEs)...\n', maxFE);
    totalTime = tic;
    
    NDS = [];
    Archive = [];
    archiveMax = config.archiveSize;
    
    % Apply grid niching if specified
    if strcmp(config.diversity, 'Grid Niching')
        useGridNiching = true;
        numGridDivisions = 10;
    else
        useGridNiching = false;
    end
    
    % Apply tournament selection if specified
    if strcmp(config.selection, 'Tournament')
        useTournament = true;
        tourSize = config.tourSize;
    else
        useTournament = false;
    end
    
    ITER = 1;
    while FEcount < maxFE && ITER <= maxIter
        % Non-dominated sorting (simple ranking)
        Ranks = zeros(popSize, 1);
        for i = 1:popSize
            for j = 1:popSize
                if i ~= j
                    if Dominate(Old_Pop(i, OBJ_START:OBJ_END), Old_Pop(j, OBJ_START:OBJ_END))
                        Ranks(j) = Ranks(j) + 1;
                    end
                end
            end
        end
        Old_Pop(:, RANK_COL) = Ranks(:, 1);
        
        % Extract or update non-dominated set
        if config.archive
            currentNDS = Old_Pop(Ranks == 1, :);
            if isempty(Archive)
                Archive = currentNDS;
            else
                Combined = [Archive; currentNDS];
                keep = true(size(Combined, 1), 1);
                for i = 1:size(Combined, 1)
                    for j = 1:size(Combined, 1)
                        if i ~= j && Dominate(Combined(j, OBJ_START:OBJ_END), Combined(i, OBJ_START:OBJ_END))
                            keep(i) = false;
                            break;
                        end
                    end
                end
                Archive = Combined(keep, :);
                if size(Archive, 1) > archiveMax
                    Archive = Archive(1:archiveMax, :);
                end
            end
            NDS = Archive(:, OBJ_START:OBJ_END);
        else
            NDS = Old_Pop(Ranks == 1, OBJ_START:OBJ_END);
        end
        
        % Apply grid niching penalty if enabled
        if useGridNiching && ~isempty(NDS) && size(NDS, 1) > 1
            minObj1 = min(NDS(:,1));
            maxObj1 = max(NDS(:,1));
            minObj2 = min(NDS(:,2));
            maxObj2 = max(NDS(:,2));
            
            cellWidth1 = (maxObj1 - minObj1) / numGridDivisions;
            cellWidth2 = (maxObj2 - minObj2) / numGridDivisions;
            
            if cellWidth1 < 1e-10, cellWidth1 = 1; end
            if cellWidth2 < 1e-10, cellWidth2 = 1; end
            
            cellCounts = zeros(numGridDivisions, numGridDivisions);
            for i = 1:size(NDS, 1)
                cellX = min(max(floor((NDS(i,1) - minObj1) / cellWidth1) + 1, 1), numGridDivisions);
                cellY = min(max(floor((NDS(i,2) - minObj2) / cellWidth2) + 1, 1), numGridDivisions);
                cellCounts(cellX, cellY) = cellCounts(cellX, cellY) + 1;
            end
            
            for i = 1:popSize
                obj1 = Old_Pop(i, OBJ_START);
                obj2 = Old_Pop(i, OBJ_START+1);
                cellX = min(max(floor((obj1 - minObj1) / cellWidth1) + 1, 1), numGridDivisions);
                cellY = min(max(floor((obj2 - minObj2) / cellWidth2) + 1, 1), numGridDivisions);
                crowdingPenalty = cellCounts(cellX, cellY) / popSize;
                Old_Pop(i, RANK_COL) = Old_Pop(i, RANK_COL) + crowdingPenalty;
            end
        end
        
        % Parent selection and offspring creation
        for i = 1:popSize
            if useTournament
                p1_idx = tournamentSelect(Old_Pop, popSize, tourSize, RANK_COL);
                p2_idx = tournamentSelect(Old_Pop, popSize, tourSize, RANK_COL);
            else
                ranks = Old_Pop(:, RANK_COL);
                invRanks = max(ranks) + 1 - ranks;
                if sum(invRanks) > 0
                    probs = invRanks / sum(invRanks);
                else
                    probs = ones(1, popSize) / popSize;
                end
                p1_idx = randsample(popSize, 1, true, probs);
                p2_idx = randsample(popSize, 1, true, probs);
            end
            
            parent1 = Old_Pop(p1_idx, 1:Chromosome_Length);
            parent2 = Old_Pop(p2_idx, 1:Chromosome_Length);
            
            % Crossover
            if rand < pCrossover
                offspring = crossover(parent1, parent2);
            else
                offspring = parent1;
            end
            
            % Mutation
            if strcmp(config.mutation, 'Polynomial')
                offspring = polynomialMutation(offspring, pMutation, numBits, Range_Start, Range_End);
            else
                for j = 1:length(offspring)
                    if rand < pMutation
                        offspring(j) = 1 - offspring(j);
                    end
                end
            end
            
            New_Pop(i, 1:Chromosome_Length) = offspring;
        end
        
        % Evaluate offspring using mo_test_function (limited by maxFE)
        for i = 1:popSize
            if FEcount >= maxFE
                break;
            end
            decoded = decodeChromosome(New_Pop(i, 1:Chromosome_Length), numBits, Range_Start, Range_End);
            objvals = mo_test_function(decoded, problemName);
            New_Pop(i, OBJ_START:OBJ_END) = objvals;
            FEcount = FEcount + 1;
        end
        
        % Replacement
        Old_Pop = New_Pop;
        
        if mod(ITER, 100) == 0 || FEcount >= maxFE
            fprintf('Iteration %d (FEs: %d / %d)\n', ITER, FEcount, maxFE);
        end
        
        ITER = ITER + 1;
    end
    
    elapsedTime = toc(totalTime);
    
    fprintf('\n=== CONFIGURATION COMPLETE ===\n');
    fprintf('Problem: %s, D=%d\n', problemName, D);
    fprintf('Total Function Evaluations: %d / %d\n', FEcount, maxFE);
    fprintf('Generations completed: %d\n', ITER-1);
    fprintf('Time elapsed: %.2f seconds\n', elapsedTime);
    
    % Load true Pareto front from file
    PF = loadTrueParetoFront(problemName, paretoFolder);
    
    % Calculate metrics using external functions - SEPARATE try-catch for each
    gd_str = 'N/A';
    igd_str = 'N/A';
    hv_str = 'N/A';
    spacing_str = 'N/A';
    spread_str = 'N/A';
    
    if ~isempty(NDS)
        % Spacing - independent try-catch
        try
            if exist('calculateSpacing', 'file')
                spacing_val = calculateSpacing(NDS);
                spacing_str = sprintf('%.6f', spacing_val);
            end
        catch ME
            fprintf('Spacing error: %s\n', ME.message);
            spacing_str = 'ERR';
        end
        
        % GD, IGD, Spread using Pareto front
        if ~isempty(PF)
            % GD - independent try-catch
            try
                if exist('calculateGD', 'file')
                    gd_val = calculateGD(NDS, PF);
                    gd_str = sprintf('%.6f', gd_val);
                end
            catch ME
                fprintf('GD error: %s\n', ME.message);
                gd_str = 'ERR';
            end
            
            % IGD - independent try-catch
            try
                if exist('calculateIGD', 'file')
                    igd_val = calculateIGD(NDS, PF);
                    igd_str = sprintf('%.6f', igd_val);
                end
            catch ME
                fprintf('IGD error: %s\n', ME.message);
                igd_str = 'ERR';
            end
            
            % Spread - independent try-catch
            try
                if exist('calculateSpread', 'file')
                    spread_val = calculateSpread(NDS, PF);
                    spread_str = sprintf('%.6f', spread_val);
                end
            catch ME
                fprintf('Spread error: %s\n', ME.message);
                spread_str = 'ERR';
            end
            
            % HV - SKIPPED (not required for assignment)
            hv_str = 'N/A';
            
            fprintf('GD: %s, IGD: %s, Spread: %s, Spacing: %s\n', ...
                gd_str, igd_str, spread_str, spacing_str);
        else
            fprintf('Warning: No Pareto front file found for %s\n', problemName);
        end
    else
        fprintf('No non-dominated solutions found!\n');
    end
    
    % Save plot
    timestamp = datetime('now', 'Format', 'yyyyMMdd_HHmmss');
    plotFileName = fullfile(resultsFolder, sprintf('%s_%s_D%d_%s.png', problemName, config.name, D, char(timestamp)));
    
    figure('Visible', 'off', 'Position', [100, 100, 800, 600]);
    if ~isempty(PF)
        plot(PF(:,1), PF(:,2), 'r+', 'MarkerSize', 6, 'DisplayName', 'True Pareto Front');
        hold on;
    end
    if ~isempty(NDS)
        scatter(NDS(:,1), NDS(:,2), 35, 'b', 'filled', 'DisplayName', 'Obtained NDS');
    end
    xlabel('f1', 'FontSize', 11);
    ylabel('f2', 'FontSize', 11);
    grid on;
    legend('show', 'Location', 'best');
    
    title_str = sprintf('%s | %s | D=%d | FEs=%d | GD=%s | IGD=%s', ...
        problemName, config.name, D, FEcount, gd_str, igd_str);
    title(title_str, 'FontSize', 9, 'Interpreter', 'none');
    
    saveas(gcf, plotFileName);
    close(gcf);
    fprintf('Plot saved to: %s\n', plotFileName);
    
    % Package metrics
    metrics.problemName = problemName;
    metrics.D = D;
    metrics.popSize = popSize;
    metrics.maxIter = ITER - 1;
    metrics.crossoverMethod = crossoverMethod;
    metrics.pCrossover = pCrossover;
    metrics.mutationMethod = config.mutation;
    metrics.pMutation = pMutation;
    metrics.numBits = numBits;
    metrics.selectionType = config.selection;
    metrics.selectionMode = 'Standard';
    metrics.diversityStrategy = config.diversity;
    metrics.useElitism = false;
    metrics.useArchive = config.archive;
    metrics.archiveSize = config.archiveSize;
    metrics.numSolutions = size(NDS, 1);
    metrics.gd = gd_str;
    metrics.igd = igd_str;
    metrics.hv = hv_str;
    metrics.spacing = spacing_str;
    metrics.spread = spread_str;
    metrics.elapsedTime = elapsedTime;
    metrics.functionEvaluations = FEcount;
    
    fprintf('\nSummary:\n');
    fprintf('  - Solutions found: %d\n', size(NDS, 1));
    fprintf('  - Function evaluations: %d / %d\n', FEcount, maxFE);
    fprintf('  - GD: %s\n', gd_str);
    fprintf('  - IGD: %s\n', igd_str);
    fprintf('  - Time: %.2f sec\n', elapsedTime);
end

%% Get problem bounds (ZDT specific)
function [Xmin, Xmax, M] = getProblemBounds(problemName, D)
    Xmin = zeros(1, D);
    Xmax = ones(1, D);
    M = 2;  % All ZDT problems have 2 objectives
    
    if strcmp(problemName, 'ZDT4')
        % ZDT4 has x1 in [0,1], x2..xD in [-5,5]
        Xmin(1) = 0;
        Xmax(1) = 1;
        for i = 2:D
            Xmin(i) = -5;
            Xmax(i) = 5;
        end
    elseif strcmp(problemName, 'ZDT6')
        % ZDT6 has all variables in [0,1]
        Xmin = zeros(1, D);
        Xmax = ones(1, D);
    end
end

%% Load true Pareto front from text file
function PF = loadTrueParetoFront(problemName, paretoFolder)
    % Build file path
    pfFile = fullfile(paretoFolder, [problemName '.txt']);
    
    % Check if file exists
    if exist(pfFile, 'file')
        PF = load(pfFile);
        fprintf('Loaded Pareto front from: %s (%d points)\n', pfFile, size(PF, 1));
    else
        fprintf('Warning: Pareto front file not found: %s\n', pfFile);
        PF = [];
    end
end

%% Helper: Tournament selection
function idx = tournamentSelect(population, popSize, tourSize, rankCol)
    bestIdx = randi(popSize);
    bestRank = population(bestIdx, rankCol);
    for i = 2:tourSize
        contenderIdx = randi(popSize);
        contenderRank = population(contenderIdx, rankCol);
        if contenderRank < bestRank
            bestIdx = contenderIdx;
            bestRank = contenderRank;
        end
    end
    idx = bestIdx;
end

%% Helper: Decode chromosome
function realVec = decodeChromosome(chromosome, numBits, Range_Start, Range_End)
    numVars = numel(Range_Start);
    realVec = zeros(1, numVars);
    for j = 1:numVars
        startIdx = (j-1)*numBits + 1;
        endIdx = startIdx + numBits - 1;
        bitValues = chromosome(startIdx:endIdx);
        intVal = sum(bitValues .* 2.^(numBits-1:-1:0));
        realVec(j) = Range_Start(j) + ((Range_End(j) - Range_Start(j)) * intVal) / (2^numBits - 1);
    end
end

%% Helper: Crossover (single-point)
function offspring = crossover(parent1, parent2)
    offspring = parent1;
    crossoverPoint = randi(length(parent1));
    offspring(crossoverPoint:end) = parent2(crossoverPoint:end);
end

%% Helper: Polynomial Mutation
function chromosome = polynomialMutation(chromosome, pMut, numBits, Range_Start, Range_End)
    eta = 20;
    numVars = numel(Range_Start);
    realVec = decodeChromosome(chromosome, numBits, Range_Start, Range_End);
    
    for j = 1:numVars
        if rand < pMut
            yl = Range_Start(j);
            yu = Range_End(j);
            y = realVec(j);
            
            if yl ~= yu
                delta1 = (y - yl) / (yu - yl);
                delta2 = (yu - y) / (yu - yl);
                rnd = rand;
                mutPow = 1 / (eta + 1);
                if rnd <= 0.5
                    xy = 1 - delta1;
                    val = 2*rnd + (1 - 2*rnd) * (xy^(eta + 1));
                    deltaq = val^mutPow - 1;
                else
                    xy = 1 - delta2;
                    val = 2*(1 - rnd) + 2*(rnd - 0.5) * (xy^(eta + 1));
                    deltaq = 1 - val^mutPow;
                end
                y = y + deltaq * (yu - yl);
                realVec(j) = min(max(y, yl), yu);
            end
        end
    end
    
    % Encode back to binary
    chromosome = zeros(1, numBits * numVars);
    for j = 1:numVars
        y = min(max(realVec(j), Range_Start(j)), Range_End(j));
        intVal = round(((y - Range_Start(j)) / (Range_End(j) - Range_Start(j))) * (2^numBits - 1));
        intVal = max(0, min(intVal, 2^numBits - 1));
        bits = bitget(intVal, numBits:-1:1);
        chromosome((j-1)*numBits + 1 : j*numBits) = bits;
    end
end

%% Helper: Dominance check
function result = Dominate(obj1, obj2)
    result = all(obj1 <= obj2) && any(obj1 < obj2);
end