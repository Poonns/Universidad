# First, close the graphical windows and clean the workspace
# Remember: Matlab/Octave are interpreted languages and the
# worskpace might contain some garbage from former executions...
clear all;
close all;

# These variables will be initialized and used internally by the functions,
# but Octave only allows the declaration of global variables in the main
# workspace, not inside the function.
# DON'T DELETE them neither change their names or use yourself for other purposes.
global gf;
global ivn;
global ovn;
global rtab;

# This variable is to get debugging messages or not
global deb;

# Your program starts here....

# No debugging. Set to 1 if you wish...
deb=0;

# First, a FIS structure to contain the fuzzy controller is created empty.
# Give it any name you wish. It will be internally stored in the global variable gf
CreateFis('Nuclear_reactor');

# The ranges for the variables used in this problem, as vectors of two components (min and max)
neutron_flux_range=[-0.002,0.002];
bar_height_range=[0.0,2.0];

# Variables are defined and attached to the FIS. Each one needs, in this order:
# The variable name, a string.
# A mark as input or output, the string 'inp' or 'out'
# The minimal value it can take, a real number
# The maximum value it can take, a real number
# Variables are mentioned as fields of a cell array (i.e.: inside { }) and declared one in each line
DefineVariables(
                {
                 'Neutron flux','inp',neutron_flux_range(1),neutron_flux_range(2)
                 'Bar height','out',bar_height_range(1),bar_height_range(2)
                }
);

# Define the membership function as generalized trapezoids. 
# The first parameter is the name of the fuzzy set (a string)
# The second parameter is the name of the variable that belongs to the set (a string)
# The variable must have been defined before; otherwise, you'll get an error

# The last four parameters are x1,x2,x3 and x4, points of the X-axis:
# x1: the point in which the ascending slope piece starts
# x2: the point in which the ascending slope piece ends
# x3: the point in which the descending slope piece starts
# x4: the point in which the descending slope piece end
# with some considerations:
# x1 and x2 may be equal to indicate a vertical slope (threshold value)
# x3 and x4 may be equal, with the same meaning
# x2 and x3 may be equal to build a triangular MF (no plateau)
# if x1 and x2 are equal, and both equal to the start of the range, 
#    MF takes value 1 for the beginning of the range, up to the start of the descending piece
# if x3 and x4 are equal, and both equal to the end of the range, 
#    MF takes value 1 from x4 to the end until the end of the range

TrapezoidalMF('Subcritical','Neutron flux',-0.002,-0.002,-0.001,0);
TrapezoidalMF('Critical','Neutron flux',-0.001,0.0,0.0,0.001);
TrapezoidalMF('Supercritical','Neutron flux',0.0,0.001,0.002,0.002);
TrapezoidalMF('Low','Bar height',0.0,0.0,0.5,1.0);
TrapezoidalMF('Normal','Bar height',0.5,1.0,1.0,1.5);
TrapezoidalMF('High','Bar height',1.0,1.5,2.0,2.0);

# Show all the membership functions defined for the requested variable, superimposed in a plot
PlotMembershipFunctions('Neutron flux','neutronfluxMF.png');
PlotMembershipFunctions('Bar height','barheightMF.png');

# Define a rule. Parameters are:
# The name of the rule, a string
# The character of the rule: is it a conjunction ('AND') of the premises or a disjunction ('OR') of them?. String 'AND, 'OR'
# The strenght of the rule, a real number. The output will be clipped by this value.
# A cell array with the premises, one at a line
# A cell array with the conclusions, one at a line
# A premise or a conclusion needs three strings:
# -The name of the variable to test (for input variables) or to assign (for output variables)
# -A connective that can be one of this strings: 
#   'is','is not','is somewhat','is not somewhat','is very','is not very','is extremely','is not extremely','is very very','is not very very'
# -The name of the fuzzy set to which the variable is supposed to belong to a certain degree
# The function checks that only input variables are used in the premises, only output variables are used in the conclussions and
# that the fuzzy sets mentioned have been declared associated to that variable.
# Rules are internally stored in the global cell array rtab

NewRule('R1','AND',1.0,
        {
         'Neutron flux','is','Subcritical'
        },
        {
         'Bar height','is','Low'
        }
);

NewRule('R2','AND',1.0,
        {
         'Neutron flux','is','Critical'
        },
        {
         'Bar height','is','Normal'
        }
);

NewRule('R3','AND',1.0,
        {
         'Neutron flux','is','Supercritical'
        },
        {
         'Bar height','is','High'
        }
);

# After all rules have been created, you must put them inside the FIS sctructure. Don't forget this call.
ActivateAllRules;

# Now, the fuzzy controller can be tested. Let's try a value for the only input variable...
flux=-0.0005;

# The simplest way of testing: all input variables are passed as a vector to Eval, which returns a vector of output variables
# (in this case, just a vector of one component)
res=Eval([flux]);
printf("Value of recommended height for a flux of %f is %f.\n",flux,res(1));

# The complete way of testing: input is as before, but EvalComplete returns four matrices.
[out ruleinp ruleout fuzzout]=EvalComplete([flux]);

ShowRuleInp(ruleinp);

printf("Value of recommended height for a flux of %f is %f.\n",flux,out(1));

PlotOutputs('Bar height',ruleout,fuzzout,'barheightOut.png','barheightAggr.png');

