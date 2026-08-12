/* =====================================================================
   Smart Waste Optimizer - Chart.js Configurations
   Dashboard + Statistics Charts
   ===================================================================== */

// Shared color palette
const COLORS = {
  green: 'rgba(22, 163, 74, 0.8)',
  greenBg: 'rgba(22, 163, 74, 0.15)',

  blue: 'rgba(59, 130, 246, 0.8)',
  blueBg: 'rgba(59, 130, 246, 0.15)',

  orange: 'rgba(245, 158, 11, 0.8)',
  orangeBg: 'rgba(245, 158, 11, 0.15)',

  red: 'rgba(239, 68, 68, 0.8)',
  redBg: 'rgba(239, 68, 68, 0.15)',

  purple: 'rgba(139, 92, 246, 0.8)',
  teal: 'rgba(20, 184, 166, 0.8)',
  gray: 'rgba(100, 116, 139, 0.8)'
};

Chart.defaults.font.family = "'Inter', sans-serif";
Chart.defaults.font.size = 12;
Chart.defaults.color = '#64748b';


/* =====================================================================
   DASHBOARD CHARTS
   ===================================================================== */

function initDashboardCharts() {

  // ------------------------------------------------------------
  // 1. Weekly Waste Trend
  // ------------------------------------------------------------

  const weeklyCtx = document.getElementById('weeklyWasteChart');

  if (weeklyCtx) {

    new Chart(weeklyCtx, {
      type: 'line',

      data: {
        labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],

        datasets: [{
          label: 'Waste (kg)',

          data: [
            42000,
            38500,
            45200,
            41800,
            47600,
            52000,
            49300
          ],

          borderColor: COLORS.green,
          backgroundColor: COLORS.greenBg,

          fill: true,
          tension: 0.4,

          pointRadius: 4,
          pointBackgroundColor: '#fff',
          pointBorderColor: COLORS.green,
          pointBorderWidth: 2
        }]
      },

      options: {
        responsive: true,
        maintainAspectRatio: false,

        plugins: {
          legend: {
            display: false
          }
        },

        scales: {
          y: {
            beginAtZero: false,
            grid: {
              color: 'rgba(0,0,0,.04)'
            }
          },

          x: {
            grid: {
              display: false
            }
          }
        }
      }
    });
  }


  // ------------------------------------------------------------
  // 2. Collection Status
  // ------------------------------------------------------------

  const collectionCtx =
    document.getElementById('collectionStatusChart');

  if (collectionCtx) {

    new Chart(collectionCtx, {
      type: 'doughnut',

      data: {
        labels: [
          'Collected',
          'Pending',
          'Overdue'
        ],

        datasets: [{
          data: [
            65,
            25,
            10
          ],

          backgroundColor: [
            COLORS.green,
            COLORS.orange,
            COLORS.red
          ],

          borderWidth: 0,
          spacing: 3
        }]
      },

      options: {
        responsive: true,
        maintainAspectRatio: false,

        cutout: '72%',

        plugins: {
          legend: {
            position: 'bottom',

            labels: {
              padding: 16,
              usePointStyle: true,
              pointStyleWidth: 10
            }
          }
        }
      }
    });
  }

  console.log('Dashboard charts initialized successfully.');
}


/* =====================================================================
   STATISTICS CHARTS
   ===================================================================== */

async function initStatisticsCharts() {

  try {

    const response =
      await fetch("http://127.0.0.1:3657/api/statistics");

    const result = await response.json();

    if (result.status[0] !== "success") {
      console.error(result.message[0]);
      return;
    }

    const stats = result.data;


    // ------------------------------------------------------------
    // 1. Waste by Month
    // ------------------------------------------------------------

    const monthCtx =
      document.getElementById('wasteByMonthChart');

    if (monthCtx) {

      new Chart(monthCtx, {
        type: 'bar',

        data: {
          labels: stats.WasteByMonth.Month,

          datasets: [{
            label: 'Total Waste (kg)',

            data: stats.WasteByMonth.Total_Waste,

            backgroundColor: [
              COLORS.green,
              COLORS.blue,
              COLORS.orange,
              COLORS.teal
            ],

            borderRadius: 8,
            borderWidth: 0
          }]
        },

        options: {
          responsive: true,
          maintainAspectRatio: false,

          plugins: {
            legend: {
              display: false
            }
          },

          scales: {
            y: {
              beginAtZero: true,

              title: {
                display: true,
                text: 'Waste (kg)'
              },

              grid: {
                color: 'rgba(0,0,0,.04)'
              }
            },

            x: {
              grid: {
                display: false
              }
            }
          }
        }
      });
    }


    // ------------------------------------------------------------
    // 2. Waste by Season
    // ------------------------------------------------------------

    const seasonCtx =
      document.getElementById('wasteBySeasonChart');

    if (seasonCtx) {

      new Chart(seasonCtx, {
        type: 'doughnut',

        data: {
          labels: stats.WasteBySeason.Season,

          datasets: [{
            data: stats.WasteBySeason.Total_Waste,

            backgroundColor: [
              COLORS.orange,
              COLORS.blue,
              COLORS.green,
              COLORS.purple
            ],

            borderWidth: 0,
            spacing: 3
          }]
        },

        options: {
          responsive: true,
          maintainAspectRatio: false,

          cutout: '60%',

          plugins: {
            legend: {
              position: 'bottom',

              labels: {
                padding: 15,
                usePointStyle: true
              }
            }
          }
        }
      });
    }


    // ------------------------------------------------------------
    // 3. Waste by Area
    // ------------------------------------------------------------

    const areaCtx =
      document.getElementById('wasteByAreaChart');

    if (areaCtx) {

      new Chart(areaCtx, {
        type: 'bar',

        data: {
          labels: stats.WasteByArea.Area_ID,

          datasets: [{
            label: 'Average Waste (kg)',

            data: stats.WasteByArea.Avg_Waste,

            backgroundColor: COLORS.green,

            borderRadius: 6
          }]
        },

        options: {
          indexAxis: 'y',

          responsive: true,
          maintainAspectRatio: false,

          plugins: {
            legend: {
              display: false
            }
          },

          scales: {
            x: {
              beginAtZero: true,

              title: {
                display: true,
                text: 'Average Waste (kg)'
              },

              grid: {
                color: 'rgba(0,0,0,.04)'
              }
            },

            y: {
              grid: {
                display: false
              }
            }
          }
        }
      });
    }


    // ------------------------------------------------------------
    // 4. Waste Type Distribution
    // ------------------------------------------------------------

    const typeCtx =
      document.getElementById('wasteTypeChart');

    if (typeCtx) {

      new Chart(typeCtx, {
        type: 'doughnut',

        data: {
          labels: stats.WasteByType.Waste_Type,

          datasets: [{
            data: stats.WasteByType.Count,

            backgroundColor: [
              COLORS.green,
              COLORS.orange,
              COLORS.blue,
              COLORS.red,
              COLORS.purple
            ],

            borderWidth: 0,
            spacing: 3
          }]
        },

        options: {
          responsive: true,
          maintainAspectRatio: false,

          cutout: '65%',

          plugins: {
            legend: {
              position: 'bottom',

              labels: {
                padding: 14,
                usePointStyle: true
              }
            }
          }
        }
      });
    }


    // ------------------------------------------------------------
    // 5. Temperature vs Waste
    // ------------------------------------------------------------

    const tempCtx =
      document.getElementById('tempVsWasteChart');

    if (tempCtx) {

      const scatterData =
        stats.TempVsWaste.Temperature_C.map(
          (temp, index) => ({
            x: temp,
            y: stats.TempVsWaste.Waste_Generated_kg[index]
          })
        );

      new Chart(tempCtx, {
        type: 'scatter',

        data: {
          datasets: [{
            label: 'Temperature vs Waste',

            data: scatterData,

            backgroundColor: COLORS.orange,

            pointRadius: 5
          }]
        },

        options: {
          responsive: true,
          maintainAspectRatio: false,

          plugins: {
            legend: {
              display: false
            }
          },

          scales: {
            x: {
              title: {
                display: true,
                text: 'Temperature (°C)'
              },

              grid: {
                color: 'rgba(0,0,0,.04)'
              }
            },

            y: {
              beginAtZero: true,

              title: {
                display: true,
                text: 'Waste (kg)'
              },

              grid: {
                color: 'rgba(0,0,0,.04)'
              }
            }
          }
        }
      });
    }


    // ------------------------------------------------------------
    // 6. Rainfall vs Waste
    // ------------------------------------------------------------

    const rainCtx =
      document.getElementById('rainVsWasteChart');

    if (rainCtx) {

      const rainData =
        stats.RainVsWaste.Rainfall_mm.map(
          (rain, index) => ({
            x: rain,
            y: stats.RainVsWaste.Waste_Generated_kg[index]
          })
        );

      new Chart(rainCtx, {
        type: 'scatter',

        data: {
          datasets: [{
            label: 'Rainfall vs Waste',

            data: rainData,

            backgroundColor: COLORS.blue,

            pointRadius: 5
          }]
        },

        options: {
          responsive: true,
          maintainAspectRatio: false,

          plugins: {
            legend: {
              display: false
            }
          },

          scales: {
            x: {
              title: {
                display: true,
                text: 'Rainfall (mm)'
              },

              grid: {
                color: 'rgba(0,0,0,.04)'
              }
            },

            y: {
              beginAtZero: true,

              title: {
                display: true,
                text: 'Waste (kg)'
              },

              grid: {
                color: 'rgba(0,0,0,.04)'
              }
            }
          }
        }
      });
    }

    console.log('Statistics charts initialized successfully.');

  } catch (error) {

    console.error(
      'Failed to load statistics charts:',
      error
    );
  }
}
// ================================================================
// AUTO INITIALIZE CHARTS
// ================================================================

document.addEventListener('DOMContentLoaded', function () {

  // Dashboard charts
  if (
    document.getElementById('weeklyWasteChart') ||
    document.getElementById('collectionStatusChart')
  ) {
    initDashboardCharts();
  }

  // Statistics charts
  if (document.getElementById('wasteByMonthChart')) {
    initStatisticsCharts();
  }

});