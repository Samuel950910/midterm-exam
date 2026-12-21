! 使用 Numerical Recipes 官方 rk4 副程式（隆巨-庫塔法）求解二階、三階、四階常微分方程式，並與解析解比對驗算
!
! 【來源說明】
!   rk4：W. H. Press, S. A. Teukolsky, W. T. Vetterling, B. P. Flannery,
!     Numerical Recipes in Fortran 77: The Art of Scientific Computing, 2nd ed.,
!     Cambridge University Press, 1992, §16.1 Runge-Kutta Method。
!     檔案 rk4.f 由學生提供（檔尾標示 (C) Copr. 1986-92 Numerical Recipes Software），
!     原封不動使用；依 Numerical Recipes 授權規定不公開散布，所以不放進 GitHub 與網站。
!   本主程式（rk4_nr_main.f90）由 AI 撰寫：提供方程式 derivs、初始條件、解析解，
!     逐步呼叫 rk4 並印出結果、誤差與收斂檢查。
!
! 編譯：gfortran -Wall -Wextra -c rk4.f
!       gfortran -Wall -Wextra -o rk4_nr rk4_nr_main.f90 rk4.o
! 執行：./rk4_nr
!
! 精度：官方 rk4 是單精度 REAL，所以 y 的計算全部用 REAL；
!       解析解用雙精度 real(8) 計算，當作「正確答案」來量誤差。
module odes_nr
  implicit none
  integer :: prob = 2          ! 目前要解的題目：2、3、4 代表二階、三階、四階
contains

  ! 方程式組 Y' = F(x, Y)。官方 rk4 以 call derivs(x, y, dydx) 呼叫，
  ! 傳入的是長度 NMAX 的工作陣列，所以這裡用假定大小陣列 y(*)。
  subroutine derivs(x, y, dydx)
    real, intent(in)  :: x, y(*)
    real, intent(out) :: dydx(*)
    select case (prob)
    case (2)   ! y'' + 3y' + 2y = 4x + 6
      dydx(1) = y(2)
      dydx(2) = 4.*x + 6. - 3.*y(2) - 2.*y(1)
    case (3)   ! y''' + y'' + 4y' + 4y = 0
      dydx(1) = y(2)
      dydx(2) = y(3)
      dydx(3) = -y(3) - 4.*y(2) - 4.*y(1)
    case (4)   ! y'''' + 5y'' + 4y = 8
      dydx(1) = y(2)
      dydx(2) = y(3)
      dydx(3) = y(4)
      dydx(4) = 8. - 5.*y(3) - 4.*y(1)
    end select
  end subroutine derivs

  ! 解析解（雙精度，用來驗算）
  real(8) function exact(x)
    real(8), intent(in) :: x
    select case (prob)
    case (2); exact = -exp(-x) + 2d0*exp(-2d0*x) + 2d0*x
    case (3); exact = 0.8d0*exp(-x) + 0.2d0*cos(2d0*x) + 0.4d0*sin(2d0*x)
    case (4); exact = cos(x) + cos(2d0*x) + 2d0
    case default; exact = 0d0
    end select
  end function exact

  ! 初始條件 Y(0)
  subroutine initial(y)
    real, intent(out) :: y(:)
    select case (prob)
    case (2); y = [1., -1.]
    case (3); y = [1., 0., 0.]
    case (4); y = [4., 0., -5., 0.]
    end select
  end subroutine initial

  ! 從 x=0 積分到 x=xend：每一步先呼叫 derivs 算 dydx，再呼叫官方 rk4；回傳 x=xend 的誤差
  real(8) function solve(n, h, xend, table)
    integer, intent(in) :: n
    real, intent(in) :: h, xend
    logical, intent(in) :: table
    interface   ! 官方 rk4 的呼叫介面（原樣照抄參數型態）
      subroutine rk4(y, dydx, n, x, h, yout, derivs)
        integer :: n
        real :: h, x, dydx(n), y(n), yout(n)
        external derivs
      end subroutine rk4
    end interface
    real :: y(n), dydx(n), yout(n), x
    integer :: i, nstep
    nstep = nint(xend / h)
    call initial(y)
    x = 0.
    if (table) then
      write(*,'(A)') '      x        RK4 y(x)        解析解 y(x)      |誤差|'
      write(*,'(F8.2,2F17.10,ES12.3)') x, y(1), exact(dble(x)), abs(dble(y(1)) - exact(dble(x)))
    end if
    do i = 1, nstep
      call derivs(x, y, dydx)                        ! 起點斜率 k1，由呼叫者先算好
      if (table .and. i == 1) write(*,'(A,4F13.8)') '  （第 1 步的 dydx = k1）', dydx
      call rk4(y, dydx, n, x, h, yout, derivs)       ! 官方介面：結果放在 yout
      y = yout
      x = i * h
      if (table .and. mod(i, 2) == 0) &
        write(*,'(F8.2,2F17.10,ES12.3)') x, y(1), exact(dble(x)), abs(dble(y(1)) - exact(dble(x)))
    end do
    solve = abs(dble(y(1)) - exact(dble(xend)))
  end function solve

end module odes_nr

program rk4_nr_main
  use odes_nr
  implicit none
  character(len=60) :: title(2:4), init(2:4), sol(2:4)
  real(8) :: e1, e2, e3, e4, dummy
  integer :: n

  title(2) = "y'' + 3y' + 2y = 4x + 6"
  init(2)  = "y(0)=1, y'(0)=-1"
  sol(2)   = "y = -e^(-x) + 2e^(-2x) + 2x"
  title(3) = "y''' + y'' + 4y' + 4y = 0"
  init(3)  = "y(0)=1, y'(0)=0, y''(0)=0"
  sol(3)   = "y = 0.8e^(-x) + 0.2cos(2x) + 0.4sin(2x)"
  title(4) = "y'''' + 5y'' + 4y = 8"
  init(4)  = "y(0)=4, y'(0)=0, y''(0)=-5, y'''(0)=0"
  sol(4)   = "y = cos(x) + cos(2x) + 2"

  write(*,'(A,ES10.2)') 'REAL 的機器精度 epsilon(1.0) = ', epsilon(1.)
  do n = 2, 4
    prob = n
    write(*,'(/A,I1,A)') '========== ', n, ' 階常微分方程式（NR 官方 rk4）=========='
    write(*,'(A,A)') '方程式：', trim(title(n))
    write(*,'(A,A)') '初始條件：', trim(init(n))
    write(*,'(A,A)') '解析解：', trim(sol(n))
    write(*,'(A,I1,A)') '改寫成 ', n, ' 個一階方程式，步長 h = 0.1，從 x = 0 算到 x = 2'
    dummy = solve(n, 0.1, 2., .true.)
    e1 = solve(n, 0.2,   2., .false.)
    e2 = solve(n, 0.1,   2., .false.)
    e3 = solve(n, 0.05,  2., .false.)
    e4 = solve(n, 0.025, 2., .false.)
    write(*,'(A)') '  收斂檢查（x = 2 的誤差）：'
    write(*,'(A,ES12.3)') '    h = 0.2  ：', e1
    write(*,'(A,ES12.3,A,F7.2)') '    h = 0.1  ：', e2, '   誤差比 = ', e1/e2
    write(*,'(A,ES12.3,A,F7.2)') '    h = 0.05 ：', e3, '   誤差比 = ', e2/e3
    write(*,'(A,ES12.3,A,F7.2)') '    h = 0.025：', e4, '   誤差比 = ', e3/e4
    write(*,'(A)') '    （四階方法：步長減半，誤差比應接近 2^4 = 16；'
    write(*,'(A)') '      誤差接近單精度捨入誤差時，比值會偏離 16）'
  end do
end program rk4_nr_main
