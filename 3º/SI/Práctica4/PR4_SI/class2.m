# First, close the graphical windows and clean the workspace
clear all;
close all;

# These variables will be initialized and used internally by the functions,
# but Octave allows the declaration of global variables only in the main
# workspace. Don't delete them neither change their names.
global gf;
global ivn;
global ovn;
global rtab;
global deb;

# Your program starts here....C

deb=0;

CreateFis('Semáforos');

density_range=[0 1];
speed_range=[0 50];
redlight_range=[0 20];
greenlight_range=[0 20];

DefineVariables(
                {
                 'Density','inp',density_range(1),density_range(2)
                 'Speed','inp',speed_range(1),speed_range(2)
                 'Redlight','out',redlight_range(1),redlight_range(2)
                 'Greenlight','out',greenlight_range(1),greenlight_range(2)
                }
);

TrapezoidalMF('Light','Density',0,0,0.1,0.3);
TrapezoidalMF('Medium-heavy','Density',0.1,0.3,0.3,0.5);
TrapezoidalMF('Heavy','Density',0.3,0.5,1.0,1.0);

TrapezoidalMF('Slow','Speed',0.0,0.0,5.0,20.0);
TrapezoidalMF('Medium-fast','Speed',5.0,20.0,20.0,35.0);
TrapezoidalMF('Fast','Speed',20.0,35.0,50.0,50.0);

TrapezoidalMF('Short','Redlight',0.0,0.5,2.0,6.0);
TrapezoidalMF('Medium-long','Redlight',2.0,6.0,6.0,10.0);
TrapezoidalMF('Long','Redlight',6.0,10.0,20.0,20.0);

TrapezoidalMF('Short','Greenlight',0.0,0.5,2.0,6.0);
TrapezoidalMF('Medium-long','Greenlight',2.0,6.0,6.0,10.0);
TrapezoidalMF('Long','Greenlight',6.0,10.0,20.0,20.0);

PlotMembershipFunctions('Density','densityMF.png');
PlotMembershipFunctions('Speed','speedMF.png');


PlotMembershipFunctions('Redlight','redlightMF.png');
PlotMembershipFunctions('Greenlight','greenlightMF.png');


NewRule('R1','AND',1.0,
        {
         'Density','is','Heavy'
         'Speed','is','Slow'
        },
        {
         'Redlight','is','Long'
         'Greenlight','is','Short'
        }
);

NewRule('R2','AND',1.0,
        {
         'Density','is','Heavy'
         'Speed','is','Medium-fast'
        },
        {
         'Redlight','is','Medium-long'
         'Greenlight','is','Medium-long'
        }
);

NewRule('R3','AND',1.0,
        {
         'Density','is','Heavy'
         'Speed','is','Fast'
        },
        {
         'Redlight','is','Short'
         'Greenlight','is','Long'
        }
);

NewRule('R4','AND',1.0,
        {
         'Density','is','Medium-heavy'
         'Speed','is','Slow'
        },
        {
         'Redlight','is','Medium-long'
         'Greenlight','is','Medium-long'
        }
);

NewRule('R5','AND',1.0,
        {
         'Density','is','Medium-heavy'
         'Speed','is','Medium-fast'
        },
        {
         'Redlight','is','Short'
         'Greenlight','is','Long'
        }
);

NewRule('R6','AND',1.0,
        {
         'Density','is','Medium-heavy'
         'Speed','is','Fast'
        },
        {
         'Redlight','is','Short'
         'Greenlight','is','Long'
        }
);

NewRule('R7','AND',1.0,
        {
         'Density','is','Light'
         'Speed','is','Slow'
        },
        {
         'Redlight','is','Short'
         'Greenlight','is','Long'
        }
);

NewRule('R8','AND',1.0,
        {
         'Density','is','Light'
         'Speed','is','Medium-fast'
        },
        {
         'Redlight','is','Short'
         'Greenlight','is','Long'
        }
);

NewRule('R9','AND',1.0,
        {
         'Density','is','Light'
         'Speed','is','Fast'
        },
        {
         'Redlight','is','Short'
         'Greenlight','is','Long'
        }
);
ActivateAllRules;

density=0.35;
speed=17;
[out ruleinp ruleout fuzzout]=EvalComplete([density speed]);

ShowRuleInp(ruleinp);

printf("For inputs of density=%f and speed=%f mph. the recommended values for the outputs are:\n",density,speed);
printf("Red light time: %f s.\n",out(1));
printf("Green light time: %f s.\n",out(2));

PlotOutputs('Redlight',ruleout,fuzzout,'redlightruleOut.png','redlightAggr.png');
PlotOutputs('Greenlight',ruleout,fuzzout,'greenlightruleOut.png','greenlightAggr.png');

