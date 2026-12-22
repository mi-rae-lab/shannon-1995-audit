import ShannonAnalytic
open ShannonAnalytic MeasureTheory

-- F(3,21) upper tail at 0.01
example : 99858396016493309182/100000000000000000000 < fTail (1/100) ∧ fTail (1/100) < 99858396016493309183/100000000000000000000 := fPrecise

-- t(7) two-sided at -3.17
example : 1570784889630611244/100000000000000000000 < tTwo (317/100) ∧ tTwo (317/100) < 1570784889630611245/100000000000000000000 := tPrecise

-- t(7) lower tail at -3.17
example : 785392444815305622/100000000000000000000 < (∫ t in Set.Iio (-(317/100:ℝ)), tKernel t / (2*tTotal)) ∧ (∫ t in Set.Iio (-(317/100:ℝ)), tKernel t / (2*tTotal)) < 785392444815305623/100000000000000000000 := tLowerPrecise

-- critical F(3,21), upper 1%
example : ∃! c : ℝ, fTail c = 1/100 ∧ 4874046197000/1000000000000 < c ∧ c < 4874046197001/1000000000000 := sharpCritical

-- critical t(7), two-sided 5%
example : ∃! c : ℝ, tTwo c = 1/20 ∧ 2364624251592/1000000000000 < c ∧ c < 2364624251593/1000000000000 := uniqueT05

-- critical t(7), two-sided 1%
example : ∃! c : ℝ, tTwo c = 1/100 ∧ 3499483297350/1000000000000 < c ∧ c < 3499483297351/1000000000000 := uniqueT01

-- critical t(7), one-sided 1%
example : ∃! c : ℝ, tTwo c / 2 = 1/100 ∧ 2997951566868/1000000000000 < c ∧ c < 2997951566869/1000000000000 := uniqueTOneSided01

