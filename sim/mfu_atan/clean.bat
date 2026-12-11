@echo off
if exist "work" (
    rd /s /q work
)
del /q transcript vsim.wlf run*.log
