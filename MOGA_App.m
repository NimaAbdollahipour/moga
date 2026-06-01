classdef MOGA_App < handle
    % MOGA_App: Programmatic MATLAB App for configuring, running, and
    % visualizing the Multi-Objective Genetic Algorithm (MOGA).
    
    properties
        % UI Components
        UIFigure             matlab.ui.Figure
        MainGridLayout       matlab.ui.container.GridLayout
        LeftPanel            matlab.ui.container.Panel
        RightPanel           matlab.ui.container.Panel
        
        % Left Panel (Configuration)
        ProblemDropDown      matlab.ui.control.DropDown
        SelectionDropDown    matlab.ui.control.DropDown
        SelectionMethod      matlab.ui.control.DropDown
        TourSizeSpinner      matlab.ui.control.Spinner
        DiversityDropDown    matlab.ui.control.DropDown
        DimensionDropDown    matlab.ui.control.DropDown
        CrossoverDropDown    matlab.ui.control.DropDown
        MutationDropDown     matlab.ui.control.DropDown
        ElitismCheckBox      matlab.ui.control.CheckBox
        ArchiveCheckBox      matlab.ui.control.CheckBox
        ArchiveSizeSpinner   matlab.ui.control.Spinner
        PopSizeEditField     matlab.ui.control.NumericEditField
        MaxIterEditField     matlab.ui.control.NumericEditField
        PXoverSlider         matlab.ui.control.Slider
        PMutSlider           matlab.ui.control.Slider
        NumBitsSpinner       matlab.ui.control.Spinner
        RunButton            matlab.ui.control.Button
        StopButton           matlab.ui.control.Button
        
        % Right Panel (Plots & Results)
        UIAxes               matlab.ui.control.UIAxes
        MetricsTable         matlab.ui.control.Table
        StatusLabel          matlab.ui.control.Label
        
        % State Variables
        IsRunning            logical = false
        StopRequested        logical = false
        PF                   double   % True Pareto Front
    end
    
    methods
        function app = MOGA_App()
            % Constructor: Set up paths and create components
            addpath('testFunctions');
            addpath('ParetoFront');
            
            app.createComponents();
            
            % Load default problem configuration
            app.ProblemDropDownValueChanged([], []);
        end
        
        function createComponents(app)
            % Create main UIFigure
            app.UIFigure = uifigure('Name', 'Multi-Objective Genetic Algorithm (MOGA) Visualizer', ...
                                    'Position', [100, 100, 1100, 680]);
            if isprop(app.UIFigure, 'Color')
                try
                    app.UIFigure.Color = [0.96 0.96 0.98];
                catch
                    % ignore
                end
            end
                                
            % Main Grid Layout
            app.MainGridLayout = uigridlayout(app.UIFigure, [1, 2]);
            app.MainGridLayout.ColumnWidth = {340, '1x'};
            app.MainGridLayout.Padding = [15 15 15 15];
            app.MainGridLayout.ColumnSpacing = 15;
            
            % Left Panel
            app.LeftPanel = uipanel(app.MainGridLayout, ...
                                    'Title', 'Configuration Parameters', ...
                                    'FontSize', 12, ...
                                    'FontWeight', 'bold');
            if isprop(app.LeftPanel, 'BackgroundColor')
                try, app.LeftPanel.BackgroundColor = [1 1 1]; end
            elseif isprop(app.LeftPanel, 'Color')
                try, app.LeftPanel.Color = [1 1 1]; end
            end
                                
            % Layout inside Left Panel
            leftLayout = uigridlayout(app.LeftPanel, [17, 2]);
            leftLayout.ColumnWidth = {130, '1x'};
            leftLayout.RowHeight = {'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 'fit', 18, 'fit'};
            leftLayout.RowSpacing = 12;
            leftLayout.ColumnSpacing = 10;
            
            % Row 1: Test Problem
            uilabel(leftLayout, 'Text', 'Test Function:', 'HorizontalAlignment', 'right', 'FontWeight', 'bold');
            app.ProblemDropDown = uidropdown(leftLayout, ...
                'Items', {'ZDT1', 'ZDT2', 'ZDT3', 'ZDT4', 'ZDT6', ...
                          'DTLZ1', 'DTLZ2', 'DTLZ3', 'DTLZ4', 'DTLZ5', 'DTLZ6', 'DTLZ7', ...
                          'SCH', 'FON', 'POL', 'KUR', ...
                          'F1', 'F2', 'F3', 'F4', 'F5', 'F6', 'F7', 'F8', 'F9'}, ...
                'Value', 'ZDT1', ...
                'ValueChangedFcn', @(src, event) app.ProblemDropDownValueChanged(src, event));
            
            % Row 2: Problem Dimension
            uilabel(leftLayout, 'Text', 'Problem Dimension (D):', 'HorizontalAlignment', 'right');
            app.DimensionDropDown = uidropdown(leftLayout, ...
                'Items', {'10', '20', '30'}, ...
                'Value', '10', ...
                'ValueChangedFcn', @(src, event) app.DimensionDropDownValueChanged(src, event));
            
            % Row 3: Selection Type
            uilabel(leftLayout, 'Text', 'Selection Type:', 'HorizontalAlignment', 'right', 'FontWeight', 'bold');
            app.SelectionDropDown = uidropdown(leftLayout, ...
                'Items', {'Roulette-Wheel', 'Tournament'}, ...
                'Value', 'Roulette-Wheel', ...
                'ValueChangedFcn', @(src, event) app.SelectionDropDownValueChanged(src, event));
                
            % Row 3: Selection Mode
            uilabel(leftLayout, 'Text', 'Selection Mode:', 'HorizontalAlignment', 'right');
            app.SelectionMethod = uidropdown(leftLayout, ...
                'Items', {'Standard', 'Rank + Crowding', 'Rank + Density'}, ...
                'Value', 'Standard');
            
            % Row 4: Tournament Size
            uilabel(leftLayout, 'Text', 'Tournament Size:', 'HorizontalAlignment', 'right');
            app.TourSizeSpinner = uispinner(leftLayout, ...
                'Limits', [2 50], ...
                'Value', 7, ...
                'Enable', 'off');
                
            % Row 5: Diversity Strategy
            uilabel(leftLayout, 'Text', 'Diversity Strategy:', 'HorizontalAlignment', 'right');
            app.DiversityDropDown = uidropdown(leftLayout, ...
                'Items', {'None', 'Crowding Distance', 'Grid Niching', 'Clustering'}, ...
                'Value', 'None');
                
            % Row 6: Population Size
            uilabel(leftLayout, 'Text', 'Population Size:', 'HorizontalAlignment', 'right');
            app.PopSizeEditField = uieditfield(leftLayout, 'numeric', ...
                'Limits', [10 5000], ...
                'Value', 100, ...
                'RoundFractionalValues', 'on');
            
            % Row 7: Max Iterations
            uilabel(leftLayout, 'Text', 'Max Iterations:', 'HorizontalAlignment', 'right');
            app.MaxIterEditField = uieditfield(leftLayout, 'numeric', ...
                'Limits', [1 10000], ...
                'Value', 200, ...
                'RoundFractionalValues', 'on');
                
            % Row 8: Crossover Method
            uilabel(leftLayout, 'Text', 'Crossover Method:', 'HorizontalAlignment', 'right');
            app.CrossoverDropDown = uidropdown(leftLayout, ...
                'Items', {'Uniform', 'Single-point', 'SBX'}, ...
                'Value', 'Uniform');
                
            % Row 9: Mutation Method
            uilabel(leftLayout, 'Text', 'Mutation Method:', 'HorizontalAlignment', 'right');
            app.MutationDropDown = uidropdown(leftLayout, ...
                'Items', {'Bit-flip', 'Random-reset', 'Polynomial'}, ...
                'Value', 'Bit-flip');
                
            % Row 10: Crossover Probability
            uilabel(leftLayout, 'Text', 'Crossover Prob:', 'HorizontalAlignment', 'right');
            app.PXoverSlider = uislider(leftLayout, ...
                'Limits', [0 1], ...
                'Value', 0.9);
                
            % Row 11: Mutation Probability
            uilabel(leftLayout, 'Text', 'Mutation Prob:', 'HorizontalAlignment', 'right');
            app.PMutSlider = uislider(leftLayout, ...
                'Limits', [0 1], ...
                'Value', 0.1);
                
            % Row 12: Bits In Representation
            uilabel(leftLayout, 'Text', 'Bits in Rep:', 'HorizontalAlignment', 'right');
            app.NumBitsSpinner = uispinner(leftLayout, ...
                'Limits', [5 100], ...
                'Value', 30);
                
            % Row 11: Elitism
            uilabel(leftLayout, 'Text', 'Elitist Replacement:', 'HorizontalAlignment', 'right');
            app.ElitismCheckBox = uicheckbox(leftLayout, ...
                'Text', '', ...
                'Value', false);
                
            % Row 12: External Archive
            uilabel(leftLayout, 'Text', 'Use External Archive:', 'HorizontalAlignment', 'right');
            app.ArchiveCheckBox = uicheckbox(leftLayout, ...
                'Text', '', ...
                'Value', false, ...
                'ValueChangedFcn', @(src, event) app.ArchiveCheckBoxValueChanged(src, event));
                
            % Row 13: Archive Size
            uilabel(leftLayout, 'Text', 'Archive Size:', 'HorizontalAlignment', 'right');
            app.ArchiveSizeSpinner = uispinner(leftLayout, ...
                'Limits', [10 1000], ...
                'Value', 200, ...
                'Enable', 'off');
                
            % Row 16: Run/Stop Buttons
            app.RunButton = uibutton(leftLayout, ...
                'Text', 'Run MOGA', ...
                'FontWeight', 'bold', ...
                'ButtonPushedFcn', @(src, event) app.RunButtonPushed(src, event));
            app.RunButton.Layout.Row = 17;
            app.RunButton.Layout.Column = 1;
            
            app.StopButton = uibutton(leftLayout, ...
                'Text', 'Stop', ...
                'FontWeight', 'bold', ...
                'Enable', 'off', ...
                'ButtonPushedFcn', @(src, event) app.StopButtonPushed(src, event));
            app.StopButton.Layout.Row = 17;
            app.StopButton.Layout.Column = 2;
            
            % Right Panel
            app.RightPanel = uipanel(app.MainGridLayout, ...
                                     'Title', 'Live Visualization & Performance Metrics', ...
                                     'FontSize', 12, ...
                                     'FontWeight', 'bold');
                                 
            rightLayout = uigridlayout(app.RightPanel, [3, 1]);
            rightLayout.RowHeight = {'1x', 150, 30};
            rightLayout.Padding = [10 10 10 10];
            rightLayout.RowSpacing = 10;
            
            % Axes
            app.UIAxes = uiaxes(rightLayout);
            title(app.UIAxes, 'Pareto Front Plot');
            grid(app.UIAxes, 'on');
            
            % Metrics Table
            app.MetricsTable = uitable(rightLayout, ...
                'ColumnName', {'Performance Metric', 'Calculated Value'}, ...
                'RowName', {}, ...
                'ColumnWidth', {220, 200}, ...
                'Data', { ...
                    'Generational Distance (GD)', 'N/A'; ...
                    'Inverted Gen. Distance (IGD)', 'N/A'; ...
                    'Hypervolume (HV)', 'N/A'; ...
                    'Spacing (S)', 'N/A'; ...
                    'Spread (Delta)', 'N/A'; ...
                    'Execution Time', 'N/A' ...
                });
            
            % Status Label
            app.StatusLabel = uilabel(rightLayout, ...
                'Text', 'Status: Ready', ...
                'FontWeight', 'bold', ...
                'FontSize', 11);
        end
        
        function ProblemDropDownValueChanged(app, ~, ~)
            fun_val = app.ProblemDropDown.Value;
            
            global Xmax Xmin M D
            fun = fun_val;
            
            % Load limits and objective configuration
            mo_Xrange;
            
            % Apply any user-selected problem dimension override
            selectedD = str2double(app.DimensionDropDown.Value);
            if isnan(selectedD)
                selectedD = D;
            end
            [Xmax, Xmin, D] = app.applySelectedDimension(fun, Xmax, Xmin, D, selectedD);
            
            % Set default population size based on variables
            app.PopSizeEditField.Value = 10 * D;
            
            % Attempt to load true Pareto Front
            pf_file = [fun '.txt'];
            if exist(pf_file, 'file')
                app.PF = load(pf_file);
            else
                app.PF = [];
            end
            
            % Pre-plot the true Pareto front
            app.updatePlot([], app.PF, M);
            if isprop(app, 'StatusLabel') && ~isempty(app.StatusLabel)
                try, app.StatusLabel.Text = sprintf('Status: Loaded %s (Variables: %d, Objectives: %d)', fun, D, M); end
            end

            % Reset metrics table
            try
                app.MetricsTable.Data = { ...
                    'Generational Distance (GD)', 'N/A'; ...
                    'Inverted Gen. Distance (IGD)', 'N/A'; ...
                    'Hypervolume (HV)', 'N/A'; ...
                    'Spacing (S)', 'N/A'; ...
                    'Spread (Delta)', 'N/A'; ...
                    'Execution Time', 'N/A' ...
                };
            catch ME
                warning('MOGA_App:MetricsTableReset', 'Failed to reset MetricsTable.Data: %s', ME.message);
            end
        end
        
        function DimensionDropDownValueChanged(app, ~, ~)
            app.PopSizeEditField.Value = 10 * str2double(app.DimensionDropDown.Value);
            app.ProblemDropDownValueChanged([], []);
        end
        
        function SelectionDropDownValueChanged(app, ~, ~)
            if strcmp(app.SelectionDropDown.Value, 'Tournament')
                app.TourSizeSpinner.Enable = 'on';
            else
                app.TourSizeSpinner.Enable = 'off';
            end
        end
        
        function ArchiveCheckBoxValueChanged(app, ~, ~)
            if app.ArchiveCheckBox.Value
                app.ArchiveSizeSpinner.Enable = 'on';
            else
                app.ArchiveSizeSpinner.Enable = 'off';
            end
        end
        
        function RunButtonPushed(app, ~, ~)
            if app.IsRunning
                return;
            end
            
            app.IsRunning = true;
            app.StopRequested = false;
            app.setControlsEnabled(false);
            
            try
                app.runAlgorithm();
            catch ME
                fprintf('DEBUG: Caught exception in runAlgorithm: id=%s message=%s\n', ME.identifier, ME.message);
                if ~isempty(ME.stack)
                    for k = 1:min(5, numel(ME.stack))
                        fprintf('DEBUG: stack(%d): %s at line %d\n', k, ME.stack(k).file, ME.stack(k).line);
                    end
                end
                try, uialert(app.UIFigure, ME.message, 'Execution Error'); end
                try, app.StatusLabel.Text = 'Status: Error occurred during execution'; end
            end
            
            app.IsRunning = false;
            app.setControlsEnabled(true);
        end
        
        function StopButtonPushed(app, ~, ~)
            if app.IsRunning
                app.StopRequested = true;
                app.StatusLabel.Text = 'Status: Stopping run...';
                app.StopButton.Enable = 'off';
            end
        end
        
        function setControlsEnabled(app, enabled)
            if enabled
                val = 'on';
                stop_val = 'off';
            else
                val = 'off';
                stop_val = 'on';
            end
            
            app.ProblemDropDown.Enable = val;
            app.DimensionDropDown.Enable = val;
            app.SelectionDropDown.Enable = val;
            app.SelectionMethod.Enable = val;
            app.DiversityDropDown.Enable = val;
            app.CrossoverDropDown.Enable = val;
            app.MutationDropDown.Enable = val;
            app.ElitismCheckBox.Enable = val;
            app.ArchiveCheckBox.Enable = val;
            
            if strcmp(app.SelectionDropDown.Value, 'Tournament') && enabled
                app.TourSizeSpinner.Enable = 'on';
            else
                app.TourSizeSpinner.Enable = 'off';
            end
            
            if app.ArchiveCheckBox.Value && enabled
                app.ArchiveSizeSpinner.Enable = 'on';
            else
                app.ArchiveSizeSpinner.Enable = 'off';
            end
            
            app.PopSizeEditField.Enable = val;
            app.MaxIterEditField.Enable = val;
            app.PXoverSlider.Enable = val;
            app.PMutSlider.Enable = val;
            app.NumBitsSpinner.Enable = val;
            
            app.RunButton.Enable = val;
            app.StopButton.Enable = stop_val;
        end
        
        function updatePlot(app, NDS, PF, M)
            cla(app.UIAxes);
            hold(app.UIAxes, 'on');
            grid(app.UIAxes, 'on');
            
            hasPF = ~isempty(PF);
            hasNDS = ~isempty(NDS);
            
            if M == 2
                if hasPF
                    plot(app.UIAxes, PF(:,1), PF(:,2), 'r+', 'MarkerSize', 5, 'DisplayName', 'True PF');
                end
                if hasNDS
                    scatter(app.UIAxes, NDS(:,1), NDS(:,2), 35, 'o', ...
                        'MarkerEdgeColor', [0 0.447 0.741], ...
                        'MarkerFaceColor', [0.301 0.745 0.933], ...
                        'DisplayName', 'Obtained NDS');
                end
                xlabel(app.UIAxes, 'Objective 1');
                ylabel(app.UIAxes, 'Objective 2');
                view(app.UIAxes, 2);
            elseif M == 3
                if hasPF
                    plot3(app.UIAxes, PF(:,1), PF(:,2), PF(:,3), 'r+', 'MarkerSize', 4, 'DisplayName', 'True PF');
                end
                if hasNDS
                    scatter3(app.UIAxes, NDS(:,1), NDS(:,2), NDS(:,3), 40, 'o', ...
                        'MarkerEdgeColor', [0 0.447 0.741], ...
                        'MarkerFaceColor', [0.301 0.745 0.933], ...
                        'DisplayName', 'Obtained NDS');
                end
                xlabel(app.UIAxes, 'Objective 1');
                ylabel(app.UIAxes, 'Objective 2');
                zlabel(app.UIAxes, 'Objective 3');
                set(app.UIAxes, 'xdir', 'reverse');
                set(app.UIAxes, 'ydir', 'reverse');
                view(app.UIAxes, 3);
            end
            
            title(app.UIAxes, sprintf('Objective Space for %s', app.ProblemDropDown.Value));
            legend(app.UIAxes, 'show', 'Location', 'best');
            hold(app.UIAxes, 'off');
        end
        
        function realVec = decodeChromosome(~, chromosome, NumBits_InRep, Range_Start, Range_End)
            Num_Vars = numel(Range_Start);
            realVec = zeros(1, Num_Vars);
            for j = 1:Num_Vars
                Ind_StartIndex = (j-1)*NumBits_InRep + 1;
                Ind_EndIndex = Ind_StartIndex + NumBits_InRep - 1;
                bitValues = chromosome(Ind_StartIndex:Ind_EndIndex);
                intVal = sum(bitValues .* 2.^(NumBits_InRep-1:-1:0));
                realVec(j) = Range_Start(j) + ((Range_End(j) - Range_Start(j)) * intVal) / (2^NumBits_InRep - 1);
            end
        end
        
        function chromosome = encodeChromosome(~, realVec, NumBits_InRep, Range_Start, Range_End)
            Num_Vars = numel(realVec);
            chromosome = zeros(1, NumBits_InRep * Num_Vars);
            for j = 1:Num_Vars
                y = min(max(realVec(j), Range_Start(j)), Range_End(j));
                intVal = round(((y - Range_Start(j)) / (Range_End(j) - Range_Start(j))) * (2^NumBits_InRep - 1));
                intVal = max(0, min(intVal, 2^NumBits_InRep - 1));
                bits = bitget(intVal, NumBits_InRep:-1:1);
                chromosome((j-1)*NumBits_InRep + 1 : j*NumBits_InRep) = bits;
            end
        end
        
        function child = sbxCrossover(app, parent1, parent2, NumBits_InRep, Range_Start, Range_End)
            p1 = app.decodeChromosome(parent1, NumBits_InRep, Range_Start, Range_End);
            p2 = app.decodeChromosome(parent2, NumBits_InRep, Range_Start, Range_End);
            eta = 20;
            child1 = zeros(size(p1));
            child2 = zeros(size(p1));
            for j = 1:numel(p1)
                u = rand;
                if u <= 0.5
                    beta = (2*u)^(1/(eta + 1));
                else
                    beta = (1 / (2 * (1 - u)))^(1/(eta + 1));
                end
                child1(j) = 0.5 * ((1 + beta) * p1(j) + (1 - beta) * p2(j));
                child2(j) = 0.5 * ((1 - beta) * p1(j) + (1 + beta) * p2(j));
            end
            child1 = min(max(child1, Range_Start), Range_End);
            child2 = min(max(child2, Range_Start), Range_End);
            if rand <= 0.5
                child = app.encodeChromosome(child1, NumBits_InRep, Range_Start, Range_End);
            else
                child = app.encodeChromosome(child2, NumBits_InRep, Range_Start, Range_End);
            end
        end
        
        function chromosome = polynomialMutation(app, chromosome, PMut, NumBits_InRep, Range_Start, Range_End)
            realVec = app.decodeChromosome(chromosome, NumBits_InRep, Range_Start, Range_End);
            eta = 20;
            for j = 1:numel(realVec)
                if rand < PMut
                    y = realVec(j);
                    yl = Range_Start(j);
                    yu = Range_End(j);
                    if yl == yu
                        continue;
                    end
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
            chromosome = app.encodeChromosome(realVec, NumBits_InRep, Range_Start, Range_End);
        end
        
        function runAlgorithm(app)
            % Execute the MOGA algorithm
            
            global Xmax Xmin M D
            fun = app.ProblemDropDown.Value;
            
            mo_Xrange;
            
            selectedD = str2double(app.DimensionDropDown.Value);
            if isnan(selectedD)
                selectedD = D;
            end
            [Xmax, Xmin, D] = app.applySelectedDimension(fun, Xmax, Xmin, D, selectedD);
            
            % Load GA parameters
            Num_Vars = D;
            Num_Obj = M;
            Range_Start = Xmin(1:Num_Vars);
            Range_End = Xmax(1:Num_Vars);
            
            NumBits_InRep = app.NumBitsSpinner.Value;
            PXover = app.PXoverSlider.Value;
            PMut = app.PMutSlider.Value;
            Pop_Size = app.PopSizeEditField.Value;
            Max_Iter = app.MaxIterEditField.Value;
            Chromosome_Length = NumBits_InRep * Num_Vars;
            
            % Calculate column indices for clarity
            CHROM_COLS = Chromosome_Length;
            OBJ_START = CHROM_COLS + 1;
            OBJ_END = CHROM_COLS + Num_Obj;
            RANK_COL = CHROM_COLS + Num_Obj + 1;
            TOTAL_COLS = CHROM_COLS + Num_Obj + 1;
            
            useTournament = strcmp(app.SelectionDropDown.Value, 'Tournament');
            selectionMode = app.SelectionMethod.Value;
            diversityStrategy = app.DiversityDropDown.Value;
            crossoverMethod = app.CrossoverDropDown.Value;
            mutationMethod = app.MutationDropDown.Value;
            useElitism = app.ElitismCheckBox.Value;
            archiveEnabled = app.ArchiveCheckBox.Value;
            archiveMax = max(10, round(app.ArchiveSizeSpinner.Value));
            Tour_Size = app.TourSizeSpinner.Value;
            Archive = [];
            maxFEs = 200000;
            FEcount = 0;
            stopByFE = false;
            
            % Initialize random stream
            RandStream.setGlobalStream(RandStream('mt19937ar', 'seed', sum(100*clock)));
            
            totalTime = tic;
            
            % Initialize populations with correct dimensions
            Old_Pop = zeros(Pop_Size, TOTAL_COLS);
            New_Pop = zeros(Pop_Size, TOTAL_COLS);
            fprintf('DEBUG: Allocated Old_Pop and New_Pop of size [%d %d]\n', size(Old_Pop,1), size(Old_Pop,2));
            
            app.StatusLabel.Text = sprintf('Status: Initializing population... | FEs: %d', FEcount);
            drawnow;
            
            % Population Initialization
            for i = 1:Pop_Size
                for j = 1:Chromosome_Length
                    Old_Pop(i, j) = round(rand);
                end
            end
            fprintf('DEBUG: Finished population initialization\n');
            
            % Evaluate initial population
            Phenotype = zeros(Pop_Size, Num_Vars);
            for i = 1:Pop_Size
                % Decode binary to real values
                for j = 1:Num_Vars
                    Ind_StartIndex = (j-1)*NumBits_InRep + 1;
                    Ind_EndIndex = Ind_StartIndex + NumBits_InRep - 1;
                    PowOf2 = NumBits_InRep - 1;
                    Pos_Sum = 0.0;
                    for k = Ind_StartIndex:Ind_EndIndex
                        Pos_Sum = Pos_Sum + Old_Pop(i, k) * 2^PowOf2;
                        PowOf2 = PowOf2 - 1;
                    end
                    Phenotype(i, j) = Range_Start(j) + ((Range_End(j) - Range_Start(j)) * Pos_Sum) / (2^NumBits_InRep - 1);
                end
                
                % Evaluate objectives
                try
                    objvals = mo_test_function(Phenotype(i, :), fun);
                    objvals = reshape(objvals, 1, Num_Obj);  % Ensure row vector
                    Old_Pop(i, OBJ_START:OBJ_END) = objvals;
                    FEcount = FEcount + 1;
                    if FEcount >= maxFEs
                        stopByFE = true;
                        break;
                    end
                catch ME
                    fprintf('DEBUG: Error evaluating individual %d: %s\n', i, ME.message);
                    rethrow(ME);
                end
            end
            fprintf('DEBUG: Completed initial objective evaluation\n');
            if stopByFE
                Old_Pop = Old_Pop(1:i, :);
                app.StatusLabel.Text = sprintf('Status: Reached %d function evaluations before evolution.', FEcount);
                NDS = Old_Pop(:, OBJ_START:OBJ_END);
                app.updatePlot(NDS, app.PF, M);
                drawnow;
                elapsedTime = toc(totalTime);
                app.calculateAndDisplayMetrics(NDS, elapsedTime);
                return;
            end
            
            % Calculate initial ranks
            Ranks = ones(Pop_Size, 1);
            for i = 1:Pop_Size
                for j = 1:Pop_Size
                    if i ~= j
                        if Dominate(Old_Pop(i, OBJ_START:OBJ_END), Old_Pop(j, OBJ_START:OBJ_END))
                            Ranks(j) = Ranks(j) + 1;
                        end
                    end
                end
            end
            fprintf('DEBUG: Ranks size = [%d %d]\n', size(Ranks,1), size(Ranks,2));
            
            % Assign ranks
            if RANK_COL <= size(Old_Pop, 2)
                Old_Pop(:, RANK_COL) = Ranks(:, 1);
            else
                error('Rank column %d exceeds Old_Pop width %d', RANK_COL, size(Old_Pop,2));
            end
            
            % Extract initial non-dominated set
            if archiveEnabled
                Archive = app.updateArchive(Archive, Old_Pop, archiveMax, diversityStrategy, OBJ_START, OBJ_END);
                NDS = Archive(:, OBJ_START:OBJ_END);
            else
                NDS = Old_Pop(Ranks == 1, OBJ_START:OBJ_END);
            end
            
            % Plot initial set
            app.updatePlot(NDS, app.PF, M);
            drawnow;
            
            % Sort by rank
            Old_Pop = sortrows(Old_Pop, RANK_COL);
            
            % Main evolutionary loop
            for ITER = 1:Max_Iter
                if app.StopRequested
                    app.StatusLabel.Text = sprintf('Status: Stopped early by user. | FEs: %d', FEcount);
                    break;
                end
                
                app.StatusLabel.Text = sprintf('Status: Iterating %d / %d | FEs: %d', ITER, Max_Iter, FEcount);
                
                Pop_Index = 1;
                while Pop_Index <= Pop_Size
                    [Parent1, Parent2] = app.selectParents(Old_Pop, useTournament, selectionMode, diversityStrategy, Tour_Size, RANK_COL, OBJ_START, OBJ_END);
                    
                    % Crossover
                    if rand <= PXover
                        switch crossoverMethod
                            case 'Single-point'
                                cp = randi([1, Chromosome_Length-1]);
                                Offspring = [Parent1(1:cp), Parent2(cp+1:Chromosome_Length)];
                            case 'SBX'
                                Offspring = app.sbxCrossover(Parent1(1:Chromosome_Length), Parent2(1:Chromosome_Length), NumBits_InRep, Range_Start, Range_End);
                            otherwise % Uniform
                                Offspring = zeros(1, Chromosome_Length);
                                for c = 1:Chromosome_Length
                                    if rand <= 0.5
                                        Offspring(c) = Parent1(c);
                                    else
                                        Offspring(c) = Parent2(c);
                                    end
                                end
                        end
                    else
                        Offspring = Parent1(1:Chromosome_Length);
                    end
                    
                    % Mutation
                    switch mutationMethod
                        case 'Random-reset'
                            for m_idx = 1:Chromosome_Length
                                if rand < PMut
                                    Offspring(m_idx) = randi([0, 1]);
                                end
                            end
                        case 'Polynomial'
                            Offspring = app.polynomialMutation(Offspring, PMut, NumBits_InRep, Range_Start, Range_End);
                        otherwise % Bit-flip
                            for m_idx = 1:Chromosome_Length
                                if rand < PMut
                                    Offspring(m_idx) = 1 - Offspring(m_idx);
                                end
                            end
                    end
                    
                    % Store offspring
                    New_Pop(Pop_Index, 1:Chromosome_Length) = Offspring;
                    Pop_Index = Pop_Index + 1;
                end
                
                % Combine populations for elitism and archive options
                if useElitism || archiveEnabled
                    Old_Pop = [Old_Pop; New_Pop];
                else
                    Old_Pop = New_Pop;
                end
                
                % Re-evaluate population
                numCandidates = size(Old_Pop, 1);
                for i = 1:numCandidates
                    % Decode
                    for j = 1:Num_Vars
                        Ind_StartIndex = (j-1)*NumBits_InRep + 1;
                        Ind_EndIndex = Ind_StartIndex + NumBits_InRep - 1;
                        PowOf2 = NumBits_InRep - 1;
                        Pos_Sum = 0.0;
                        for k = Ind_StartIndex:Ind_EndIndex
                            Pos_Sum = Pos_Sum + Old_Pop(i, k) * 2^PowOf2;
                            PowOf2 = PowOf2 - 1;
                        end
                        Phenotype(i, j) = Range_Start(j) + ((Range_End(j) - Range_Start(j)) * Pos_Sum) / (2^NumBits_InRep - 1);
                    end
                    
                    % Evaluate
                    try
                        objvals = mo_test_function(Phenotype(i, :), fun);
                        objvals = reshape(objvals, 1, Num_Obj);
                        Old_Pop(i, OBJ_START:OBJ_END) = objvals;
                        FEcount = FEcount + 1;
                        if FEcount >= maxFEs
                            stopByFE = true;
                            break;
                        end
                    catch ME
                        fprintf('DEBUG: Error re-evaluating individual %d: %s\n', i, ME.message);
                        rethrow(ME);
                    end
                end
                if stopByFE
                    Old_Pop = Old_Pop(1:i, :);
                end
                
                % Recalculate ranks
                numCandidates = size(Old_Pop, 1);
                Ranks = ones(numCandidates, 1);
                for i = 1:numCandidates
                    for j = 1:numCandidates
                        if i ~= j
                            if Dominate(Old_Pop(i, OBJ_START:OBJ_END), Old_Pop(j, OBJ_START:OBJ_END))
                                Ranks(j) = Ranks(j) + 1;
                            end
                        end
                    end
                end
                Old_Pop(:, RANK_COL) = Ranks(:, 1);
                Old_Pop = sortrows(Old_Pop, RANK_COL);
                if size(Old_Pop, 1) > Pop_Size
                    Old_Pop = Old_Pop(1:Pop_Size, :);
                end
                
                % Extract and filter non-dominated set
                if archiveEnabled
                    Archive = app.updateArchive(Archive, Old_Pop, archiveMax, diversityStrategy, OBJ_START, OBJ_END);
                    NDSnew = Archive(:, OBJ_START:OBJ_END);
                else
                    NDSnew = Old_Pop(Ranks == 1, OBJ_START:OBJ_END);
                    NDSnew = [NDSnew; NDS];
                end
                
                % Remove dominated solutions
                p1 = size(NDSnew, 1);
                q = 1;
                NDL = [];
                for i = 1:p1
                    isDominated = false;
                    for j = 1:p1
                        if i ~= j && Dominate(NDSnew(j, :), NDSnew(i, :))
                            isDominated = true;
                            break;
                        end
                    end
                    if ~isDominated
                        NDL(q, :) = NDSnew(i, :);
                        q = q + 1;
                    end
                end
                if stopByFE
                    app.StatusLabel.Text = sprintf('Status: Reached %d function evaluations. | FEs: %d', FEcount, FEcount);
                    break;
                end
                
                if ~isempty(NDL)
                    NDS = unique(NDL, 'rows');
                else
                    NDS = [];
                end
                
                % Update plot periodically
                if mod(ITER, 5) == 0 || ITER == Max_Iter
                    app.updatePlot(NDS, app.PF, M);
                    drawnow;
                end
            end
            
            elapsedTime = toc(totalTime);
            
            if ~app.StopRequested
                app.StatusLabel.Text = sprintf('Status: Finished in %.2f seconds | FEs: %d', elapsedTime, FEcount);
            end
            
            % Final plot update
            app.updatePlot(NDS, app.PF, M);
            drawnow;
            
            % Calculate and display metrics
            app.calculateAndDisplayMetrics(NDS, elapsedTime);
        end
        
        function [Xmax, Xmin, D] = applySelectedDimension(app, fun, Xmax, Xmin, D, selectedD)
            % Adjust range arrays and dimension when the user picks a custom D.
            if selectedD == D
                return;
            end
            switch fun
                case {'SCH', 'FON', 'POL', 'KUR'}
                    % Fixed-dimension problems: ignore custom D selection.
                    D = numel(Xmax);
                case {'ZDT1', 'ZDT2', 'ZDT3', 'ZDT6', 'DTLZ1', 'DTLZ2', 'DTLZ3', 'DTLZ4', 'DTLZ5', 'DTLZ6', 'DTLZ7', 'F1', 'F7', 'F8'}
                    Xmax = ones(1, selectedD);
                    Xmin = zeros(1, selectedD);
                    D = selectedD;
                case 'ZDT4'
                    Xmax = [1 5 * ones(1, selectedD - 1)];
                    Xmin = [0 -5 * ones(1, selectedD - 1)];
                    D = selectedD;
                case {'F2', 'F3', 'F4', 'F5', 'F9'}
                    Xmax = [1 ones(1, selectedD - 1)];
                    Xmin = [0 -1 * ones(1, selectedD - 1)];
                    D = selectedD;
                case 'F6'
                    Xmax = [1 1 ones(1, selectedD - 2)];
                    Xmin = [0 0 -1 * ones(1, selectedD - 2)];
                    D = selectedD;
                otherwise
                    D = selectedD;
            end
        end
        
        function calculateAndDisplayMetrics(app, NDS, elapsedTime)
            % Calculate and display performance metrics
            
            if isempty(NDS)
                fprintf('DEBUG: NDS is empty. elapsedTime=%.2f\n', elapsedTime);
                try
                    app.MetricsTable.Data = { ...
                        'Generational Distance (GD)', 'N/A (Empty NDS)'; ...
                        'Inverted Gen. Distance (IGD)', 'N/A (Empty NDS)'; ...
                        'Hypervolume (HV)', 'N/A (Empty NDS)'; ...
                        'Spacing (S)', 'N/A (Empty NDS)'; ...
                        'Spread (Delta)', 'N/A (Empty NDS)'; ...
                        'Execution Time', sprintf('%.2f s', elapsedTime) ...
                    };
                catch ME
                    warning('MOGA_App:MetricsTableEmptyNDS', 'Failed to set MetricsTable.Data: %s', ME.message);
                end
                return;
            end
            
            fprintf('DEBUG: calculateAndDisplayMetrics: NDS size = [%d %d], elapsedTime=%.2f\n', ...
                size(NDS,1), size(NDS,2), elapsedTime);
            
            % Spacing
            try
                SpacingVal = calculateSpacing(NDS);
                spacing_str = sprintf('%.6f', SpacingVal);
                fprintf('DEBUG: SpacingVal=%f\n', SpacingVal);
            catch ME
                fprintf('DEBUG: calculateSpacing failed: %s\n', ME.message);
                spacing_str = 'ERR';
            end
            
            % Hypervolume
            % Hypervolume calculation disabled: set to N/A to avoid compatibility issues
            hv_str = 'N/A (disabled)';
            fprintf('DEBUG: Hypervolume calculation disabled; hv_str=%s\n', hv_str);
            
            % Metrics that require true PF
            if ~isempty(app.PF)
                try
                    GDVal = calculateGD(NDS, app.PF);
                    gd_str = sprintf('%.6f', GDVal);
                    fprintf('DEBUG: GDVal=%f\n', GDVal);
                catch ME
                    fprintf('DEBUG: calculateGD failed: %s\n', ME.message);
                    gd_str = 'ERR';
                end
                
                try
                    IGDVal = calculateIGD(NDS, app.PF);
                    igd_str = sprintf('%.6f', IGDVal);
                    fprintf('DEBUG: IGDVal=%f\n', IGDVal);
                catch ME
                    fprintf('DEBUG: calculateIGD failed: %s\n', ME.message);
                    igd_str = 'ERR';
                end
                
                try
                    SpreadVal = calculateSpread(NDS, app.PF);
                    spread_str = sprintf('%.6f', SpreadVal);
                    fprintf('DEBUG: SpreadVal=%f\n', SpreadVal);
                catch ME
                    fprintf('DEBUG: calculateSpread failed: %s\n', ME.message);
                    spread_str = 'ERR';
                end
            else
                gd_str = 'N/A (No PF file)';
                igd_str = 'N/A (No PF file)';
                spread_str = 'N/A (No PF file)';
            end
            
            time_str = sprintf('%.2f s', elapsedTime);
            
            % Update table
            try
                newTable = { ...
                    'Generational Distance (GD)', gd_str; ...
                    'Inverted Gen. Distance (IGD)', igd_str; ...
                    'Hypervolume (HV)', hv_str; ...
                    'Spacing (S)', spacing_str; ...
                    'Spread (Delta)', spread_str; ...
                    'Execution Time', time_str ...
                };
                fprintf('DEBUG: Assigning new MetricsTable.Data of size [%d %d]\n', size(newTable,1), size(newTable,2));
                app.MetricsTable.Data = newTable;
            catch ME
                warning('MOGA_App:MetricsTableAssign', 'Failed to assign MetricsTable.Data: %s', ME.message);
            end
            
            % Save metrics and settings to CSV
            app.saveRunToCSV(gd_str, igd_str, hv_str, spacing_str, spread_str, elapsedTime, NDS);
        end
        
        function saveRunToCSV(app, gd_str, igd_str, hv_str, spacing_str, spread_str, elapsedTime, NDS)
            % Save run metrics and settings to CSV file with timestamp
            csvFileName = 'moga_runs.csv';
            
            % Gather configuration settings
            timestamp = datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss');
            problemName = app.ProblemDropDown.Value;
            dimensionD = str2double(app.DimensionDropDown.Value);
            popSize = app.PopSizeEditField.Value;
            maxIter = app.MaxIterEditField.Value;
            crossoverMethod = app.CrossoverDropDown.Value;
            pCrossover = app.PXoverSlider.Value;
            mutationMethod = app.MutationDropDown.Value;
            pMutation = app.PMutSlider.Value;
            numBits = app.NumBitsSpinner.Value;
            selectionType = app.SelectionDropDown.Value;
            selectionMode = app.SelectionMethod.Value;
            diversityStrategy = app.DiversityDropDown.Value;
            useElitism = app.ElitismCheckBox.Value;
            useArchive = app.ArchiveCheckBox.Value;
            archiveSize = app.ArchiveSizeSpinner.Value;
            numSolutions = size(NDS, 1);
            
            % Prepare row data
            rowData = {char(timestamp), problemName, dimensionD, popSize, maxIter, ...
                crossoverMethod, pCrossover, mutationMethod, pMutation, numBits, ...
                selectionType, selectionMode, diversityStrategy, useElitism, useArchive, archiveSize, ...
                numSolutions, gd_str, igd_str, hv_str, spacing_str, spread_str, elapsedTime};
            
            % Check if file exists
            if isfile(csvFileName)
                % Append to existing file
                T = readtable(csvFileName);
                % Convert to cell array and append new row
                data = table2cell(T);
                data = [data; rowData];
                writetable(cell2table(data, 'VariableNames', T.Properties.VariableNames), csvFileName);
            else
                % Create new file with headers
                headers = {'Timestamp', 'Problem', 'D', 'PopSize', 'MaxIter', ...
                    'CrossoverMethod', 'PCrossover', 'MutationMethod', 'PMutation', 'NumBits', ...
                    'SelectionType', 'SelectionMode', 'DiversityStrategy', 'Elitism', 'Archive', 'ArchiveSize', ...
                    'NumSolutions', 'GD', 'IGD', 'HV', 'Spacing', 'Spread', 'ExecutionTime_sec'};
                T = array2table(rowData, 'VariableNames', headers);
                writetable(T, csvFileName);
            end
            
            fprintf('Run saved to %s\n', csvFileName);
        end

        function [parent1, parent2] = selectParents(app, population, useTournament, selectionMode, diversityStrategy, tourSize, rankCol, objStart, objEnd)
            n = size(population, 1);
            if n < 2
                parent1 = population(1, :);
                parent2 = population(1, :);
                return;
            end

            objectives = population(:, objStart:objEnd);
            crowdDist = zeros(n, 1);
            density = ones(n, 1);
            if strcmp(selectionMode, 'Rank + Crowding') || strcmp(diversityStrategy, 'Crowding Distance')
                crowdDist = app.computeCrowdingDistance(objectives);
            end
            if strcmp(selectionMode, 'Rank + Density') || strcmp(diversityStrategy, 'Grid Niching')
                density = app.computeGridDensity(objectives, 6);
            elseif strcmp(diversityStrategy, 'Clustering')
                density = app.computeClusterDensity(objectives, 5);
            end

            if useTournament
                Tour_List = population(randi(n, tourSize, 1), :);
                tourObjs = Tour_List(:, objStart:objEnd);
                tourRanks = Tour_List(:, rankCol);
                tourCrowd = app.computeCrowdingDistance(tourObjs);
                tourDensity = app.computeGridDensity(tourObjs, 6);
                [~, order] = sortrows([tourRanks, -tourCrowd, tourDensity], [1, 2, 3]);
                parent1 = Tour_List(order(1), :);
                parent2 = Tour_List(order(2), :);
            else
                max_rank = max(population(:, rankCol));
                rank_diff = max_rank - population(:, rankCol);
                Fitness_Props = rank_diff + 1;
                if strcmp(selectionMode, 'Rank + Crowding')
                    Fitness_Props = Fitness_Props .* (1 + crowdDist);
                elseif strcmp(selectionMode, 'Rank + Density')
                    Fitness_Props = Fitness_Props .* (1 ./ (1 + density));
                end
                if sum(Fitness_Props) == 0
                    Fitness_Props = ones(n, 1) / n;
                else
                    Fitness_Props = Fitness_Props / sum(Fitness_Props);
                end

                parent1_idx = app.weightedPick(Fitness_Props);
                parent2_idx = app.weightedPick(Fitness_Props, parent1_idx);
                parent1 = population(parent1_idx, :);
                parent2 = population(parent2_idx, :);
            end
        end

        function idx = weightedPick(~, weights, avoid)
            if nargin < 3 || isempty(avoid)
                avoid = 0;
            end
            r = rand;
            cumulative = 0;
            idx = 1;
            for i = 1:numel(weights)
                if i == avoid
                    continue;
                end
                cumulative = cumulative + weights(i);
                if cumulative >= r
                    idx = i;
                    return;
                end
            end
            if avoid == 1
                idx = 2;
            else
                idx = 1;
            end
        end

        function distances = computeCrowdingDistance(~, objectives)
            [n, m] = size(objectives);
            distances = zeros(n, 1);
            if n <= 2
                distances(:) = inf;
                return;
            end
            for obj_idx = 1:m
                [sortedVals, order] = sort(objectives(:, obj_idx));
                distances(order(1)) = inf;
                distances(order(end)) = inf;
                rangeVal = sortedVals(end) - sortedVals(1);
                if rangeVal <= 0
                    continue;
                end
                for i = 2:n-1
                    distances(order(i)) = distances(order(i)) + (sortedVals(i+1) - sortedVals(i-1)) / rangeVal;
                end
            end
        end

        function density = computeGridDensity(~, objectives, numBins)
            [n, m] = size(objectives);
            density = ones(n, 1);
            if n == 0
                return;
            end
            if nargin < 3
                numBins = 6;
            end
            bins = zeros(n, m);
            for j = 1:m
                minVal = min(objectives(:, j));
                maxVal = max(objectives(:, j));
                rangeVal = maxVal - minVal;
                if rangeVal <= eps
                    bins(:, j) = 1;
                else
                    normalized = (objectives(:, j) - minVal) ./ rangeVal;
                    bins(:, j) = min(numBins, max(1, ceil(normalized * numBins)));
                end
            end
            [~, ~, ids] = unique(bins, 'rows');
            for i = 1:n
                density(i) = sum(ids == ids(i));
            end
        end

        function density = computeClusterDensity(~, objectives, numClusters)
            [n, m] = size(objectives);
            density = ones(n, 1);
            if n == 0
                return;
            end
            if nargin < 3
                numClusters = min(5, n);
            end
            if n <= numClusters
                density(:) = 1;
                return;
            end
            [~, order] = sortrows(objectives);
            bins = zeros(n, m);
            blockSize = max(1, floor(n / numClusters));
            for k = 1:numClusters
                idx = (k-1)*blockSize + 1 : min(n, k*blockSize);
                bins(order(idx), :) = k;
            end
            [~, ~, ids] = unique(bins, 'rows');
            for i = 1:n
                density(i) = sum(ids == ids(i));
            end
        end

        function Archive = updateArchive(app, archivePop, candidatePop, archiveMax, diversityStrategy, objStart, objEnd)
            if isempty(candidatePop)
                Archive = archivePop;
                return;
            end
            Archive = [archivePop; candidatePop];
            Archive = unique(Archive, 'rows');
            objectives = Archive(:, objStart:objEnd);
            keep = true(size(Archive, 1), 1);
            for i = 1:size(Archive, 1)
                for j = 1:size(Archive, 1)
                    if i ~= j && Dominate(objectives(j, :), objectives(i, :))
                        keep(i) = false;
                        break;
                    end
                end
            end
            Archive = Archive(keep, :);
            if size(Archive, 1) <= archiveMax
                return;
            end
            switch diversityStrategy
                case 'Crowding Distance'
                    scores = app.computeCrowdingDistance(Archive(:, objStart:objEnd));
                    [~, order] = sort(scores, 'descend');
                case 'Grid Niching'
                    scores = app.computeGridDensity(Archive(:, objStart:objEnd), 8);
                    [~, order] = sort(scores, 'ascend');
                case 'Clustering'
                    scores = app.computeClusterDensity(Archive(:, objStart:objEnd), 6);
                    [~, order] = sort(scores, 'ascend');
                otherwise
                    order = 1:size(Archive, 1);
            end
            Archive = Archive(order(1:archiveMax), :);
        end
    end
end