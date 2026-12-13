# Written by scripts/update.sh for each glsec release on PyPI. Don't edit by hand.
from setuptools import setup

setup(
    name="glsec-pre-commit",
    version="0.0.0",
    install_requires=["glsec==1.31.0"],
)
