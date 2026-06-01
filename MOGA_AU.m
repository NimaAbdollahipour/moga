% Multi-Objective Genetic Algorithm
%A.Unveren
clear all;
clc

format long
%Xmax Ub, Xmin Lb, M #of objectives, D # of variables. 
global Xmax Xmin M D

addpath('testFunctions');
addpath('ParetoFront');

tic    
    
%rand('state',sum(100*clock))
RandStream.setGlobalStream(RandStream('mt19937ar','seed',sum(100*clock)));

fun='ZDT1';       % choose problem
PF = load('ZDT1.txt');
mo_Xrange;
     



Num_Vars=D;
Num_Obj=M;
Range_Start(1:Num_Vars)=Xmin;
Range_End(1:Num_Vars)=Xmax;

% GA Parameters
NumBits_InRep=30;
PXover=0.9;
PMut=0.1;
Pop_Size=10*Num_Vars;
Elite_Size=round(0.20*Pop_Size);
Max_Iter=200;
Chromosome_Length=NumBits_InRep*Num_Vars;

Old_Pop=zeros(Pop_Size,Chromosome_Length+Num_Obj+1);
New_Pop=Old_Pop;

tic % initiate a time watch object

% Population Initialization
for i=1:Pop_Size,
   for j=1:Chromosome_Length,
      Old_Pop(i,j)=round(rand);
   end
end

% Find fitness values for each chromosome

for i=1:Pop_Size,
   for j=1:Num_Vars,      
      Ind_StartIndex=(j-1)*NumBits_InRep+1;
      Ind_EndIndex=Ind_StartIndex+NumBits_InRep-1;
      PowOf2=NumBits_InRep-1;
      Pos_Sum=0.0;
      for k=Ind_StartIndex:Ind_EndIndex,         
      	Pos_Sum=Pos_Sum+Old_Pop(i,k)*2^PowOf2;
        PowOf2=PowOf2-1;
   	  end
   	Phenotype(i,j)=Range_Start(j)+((Range_End(j)-Range_Start(j))*Pos_Sum)/(2^NumBits_InRep-1);
   end
   Old_Pop(i,Chromosome_Length+1:Chromosome_Length+Num_Obj)=mo_test_function(Phenotype(i,:),fun);           
end

%Calculate rank of each individual
Ranks=ones(Pop_Size,1);
for i=1:Pop_Size,
    for j=1:Pop_Size,
        if (i~=j)
            if Dominate(Old_Pop(i,Chromosome_Length+1:Chromosome_Length+Num_Obj),Old_Pop(j,Chromosome_Length+1:Chromosome_Length+Num_Obj))
                Ranks(j)=Ranks(j)+1;
            end
        end
                
    end
    
end



Old_Pop(:,Chromosome_Length+Num_Obj+1)=Ranks(:,1);
NDS=Old_Pop((Ranks==1),Chromosome_Length+1:Chromosome_Length+Num_Obj);

if M==2,
   plot(PF(:,1),PF(:,2),'r+',NDS(:,1),NDS(:,2),'o'); 

elseif M==3
           plot3(NDS(:,1),NDS(:,2),NDS(:,3),'o'); 
           
end
drawnow

Old_Pop=sortrows(Old_Pop,Chromosome_Length+Num_Obj+1);
% MOGAs Evolutionary Cycle: Roulette-Wheel Selection and Uniform Crossover is implemented

for ITER=1:Max_Iter,
    fprintf('ITER= %d  \n',ITER);
    
    % Elitist selection
    %New_Pop(1:Elite_Size,:)=Old_Pop(1:Elite_Size,:);
    
    Pop_Index=1;%Elite_Size+1;
    
    while Pop_Index <= Pop_Size,
        % Roulette-Wheel Selection
        Fitness_Props(1:Pop_Size)=(max(Old_Pop(:,Chromosome_Length+Num_Obj+1))-Old_Pop(:,Chromosome_Length+Num_Obj+1))...
            /sum(max(Old_Pop(:,Chromosome_Length+Num_Obj+1))-Old_Pop(:,Chromosome_Length+Num_Obj+1));
        RNum=rand;
        PSum=0.0;
        for i=1:Pop_Size,
            PSum=PSum+Fitness_Props(i);
            if PSum>RNum
                break;
            end
        end
        Parent1=Old_Pop(i,:);
        RNum=rand;
        PSum=0.0;
        for i=1:Pop_Size,
            PSum=PSum+Fitness_Props(i);
            if PSum>RNum
                break;
            end
        end
        Parent2=Old_Pop(i,:);
        
        % Uniform Crosover
        if rand <=PXover,
            for i=1:Chromosome_Length,
                if rand <=0.5
                    Offspring(i)=Parent1(i);
                else
                    Offspring(i)=Parent2(i);
                end
            end
        else % reproduction
            Offspring=Parent1(1:Chromosome_Length);
        end
        
        % Point mutation
        for i=1:Chromosome_Length,
            if rand < PMut
                Offspring(i)=1-Offspring(i);            
            end
        end
        
        New_Pop(Pop_Index,1:Chromosome_Length)=Offspring;
        Pop_Index=Pop_Index+1;
    end 
    
    Old_Pop=New_Pop;
    
    % Find fitness values for each chromosome
    
    for i=1:Pop_Size,
        for j=1:Num_Vars,      
            Ind_StartIndex=(j-1)*NumBits_InRep+1;
            Ind_EndIndex=Ind_StartIndex+NumBits_InRep-1;
            PowOf2=NumBits_InRep-1;
            Pos_Sum=0.0;
            for k=Ind_StartIndex:Ind_EndIndex,         
                Pos_Sum=Pos_Sum+Old_Pop(i,k)*2^PowOf2;
                PowOf2=PowOf2-1;
            end
            Phenotype(i,j)=Range_Start(j)+((Range_End(j)-Range_Start(j))*Pos_Sum)/(2^NumBits_InRep-1);
        end
        Old_Pop(i,Chromosome_Length+1:Chromosome_Length+Num_Obj)=mo_test_function(Phenotype(i,:),fun);
    end
    %Calculate rank of each individual
Ranks=ones(Pop_Size,1);
for i=1:Pop_Size,
    for j=1:Pop_Size,
        if (i~=j)
            if Dominate(Old_Pop(i,Chromosome_Length+1:Chromosome_Length+Num_Obj),Old_Pop(j,Chromosome_Length+1:Chromosome_Length+Num_Obj))
                Ranks(j)=Ranks(j)+1;
            end
        end
                
    end
    
end
Old_Pop(:,Chromosome_Length+Num_Obj+1)=Ranks(:,1);
Old_Pop=sortrows(Old_Pop,Chromosome_Length+Num_Obj+1);

NDSnew=Old_Pop((Ranks==1),Chromosome_Length+1:Chromosome_Length+Num_Obj);
NDSnew=[NDSnew;NDS];
clear NDS
A1=NDSnew;
p1=size(NDSnew,1);
q=1;
for i=1:p1
    f=0;
    for j=1:p1
        if (A1(j,1)<A1(i,1)&& A1(j,2)<=A1(i,2) || A1(j,1)<=A1(i,1)&& A1(j,2)<A1(i,2)) %Dominate(A1(j,:),A1(i,:))%
            f=1;
            break;
        end
    end
    if(f==0)
        NDL(q,:)=A1(i,:);
        q=q+1;
    end
end

A1=NDL;
NDS=A1;
clear A1 
clear NDSnew
clear NDL

if M==2,
   plot(PF(:,1),PF(:,2),'r+',NDS(:,1),NDS(:,2),'o'); 

elseif M==3
           plot3(NDS(:,1),NDS(:,2),NDS(:,3),'o','MarkerSize',5); 
           set(gca,'xdir','reverse'); set(gca,'ydir','reverse');
end
drawnow

    
end

GD=calculateGD(NDS,PF)

IGD=calculateIGD(NDS,PF)
toc      





