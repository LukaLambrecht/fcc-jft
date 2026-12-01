# Run pythia 8 in key4hep environment.

# Notes:
# - k4run options: Pythia8 (k4Gen) -> HepMC3 ascii.
# - Required environment variables: CARD, NEV, HEPMC_OUT

import os
from Gaudi.Configuration import WARNING
from Configurables import ApplicationMgr, PythiaInterface, GenAlg, HepMCFileWriter, k4DataSvc
pythia = PythiaInterface()
pythia.pythiacard = os.environ["CARD"]
pythia.doEvtGenDecays = False
pythia.printPythiaStatistics = False
pythia.pythiaExtraSettings = [""]
gen = GenAlg("Pythia8")
gen.SignalProvider = pythia
gen.hepmc.Path = "hepmc"
out = HepMCFileWriter("HepMCFileWriter")
out.hepmc.Path = "hepmc"
out.Filename = os.environ["HEPMC_OUT"]
ApplicationMgr(EvtSel="NONE", EvtMax=int(os.environ["NEV"]), OutputLevel=WARNING,
               ExtSvc=[k4DataSvc("EventDataSvc"), "RndmGenSvc"], TopAlg=[gen, out])
